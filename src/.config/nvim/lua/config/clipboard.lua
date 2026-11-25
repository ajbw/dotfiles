-- Clipboard: copy with OSC 52, paste with kitty's OSC 5522 clipboard protocol
-- (https://sw.kovidgoyal.net/kitty/clipboard/). OSC 5522 read requests carry a password, so kitty
-- (left at clipboard_control read-clipboard-ask) can be told to "allow always" for nvim only,
-- while other programs that read the clipboard are still prompted. Works the same locally and in
-- a container, since the escape sequences pass through the pty.
local function osc5522_password()
  -- Random per-machine password, kept out of the dotfiles repo so other programs can't reuse it
  local path = vim.fn.stdpath("state") .. "/osc5522-password"
  local f = io.open(path, "r")
  if f then
    local pw = f:read("*l")
    f:close()
    if pw and pw ~= "" then
      return pw
    end
  end
  local pw = vim.text.hexencode(assert(vim.uv.random(24)))
  vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
  f = assert(io.open(path, "w"))
  f:write(pw, "\n")
  f:close()
  vim.uv.fs_chmod(path, tonumber("600", 8))
  return pw
end

local function ui_send(s)
  if vim.api.nvim_ui_send then
    vim.api.nvim_ui_send(s)
  else
    io.stdout:write(s)
  end
end

local function osc5522_paste(reg)
  return function()
    local b64 = vim.base64.encode
    local meta = { "type=read", "pw=" .. b64(osc5522_password()), "name=" .. b64("Neovim") }
    if reg == "*" then
      table.insert(meta, "loc=primary")
    end

    local chunks, done, err = {}, false, nil
    local id = vim.api.nvim_create_autocmd("TermResponse", {
      callback = function(ev)
        local seq = type(ev.data) == "table" and ev.data.sequence or ev.data
        local m, payload = tostring(seq):match("^\027%]5522;([^;]*);?([A-Za-z0-9+/=]*)")
        if not m or not m:match("type=read") then
          return
        end
        local status = m:match("status=(%w+)")
        if status == "DATA" then
          local ok, data = pcall(vim.base64.decode, payload)
          if ok then
            table.insert(chunks, data)
          end
        elseif status == "DONE" then
          done = true
          return true
        elseif status ~= "OK" then
          err, done = status, true
          return true
        end
      end,
    })

    ui_send(("\027]5522;%s;%s\027\\"):format(table.concat(meta, ":"), b64("text/plain")))

    -- Generous timeout: kitty may be showing a permission prompt
    local ok = vim.wait(30000, function()
      return done
    end)
    if not ok then
      pcall(vim.api.nvim_del_autocmd, id)
      vim.notify("Timed out waiting for an OSC 5522 clipboard response from the terminal", vim.log.levels.WARN)
      return 0
    end
    if err then
      vim.notify("Clipboard read refused by the terminal: " .. err, vim.log.levels.WARN)
      return 0
    end
    return vim.split(table.concat(chunks), "\n")
  end
end

vim.g.clipboard = {
  name = "osc52-copy+osc5522-paste",
  copy = {
    ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
    ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
  },
  paste = {
    ["+"] = osc5522_paste("+"),
    ["*"] = osc5522_paste("*"),
  },
}

-- Ask before a paste (Cmd+V, i.e. bracketed paste) into the Claude Code terminal buffer.
-- Terminal buffers are named term://{cwd}//{pid}:{cmd}; match claude in the command only.
do
  local orig_paste = vim.paste
  local cancelled = false
  vim.paste = function(lines, phase)
    local cmd = vim.api.nvim_buf_get_name(0):match("^term://.-//%d+:(.*)$")
    if vim.bo.buftype == "terminal" and cmd and cmd:match("claude") then
      if phase == -1 or phase == 1 then -- start of a paste: single chunk, or first of a stream
        local preview = (lines[1] or ""):sub(1, 80)
        local more = #lines > 1 and ("\n… (%d+ lines)"):format(#lines) or ""
        cancelled = vim.fn.confirm("Paste into Claude Code?\n" .. preview .. more, "&Yes\n&No", 2) ~= 1
      end
      if cancelled then
        return false -- cancels the rest of a streamed paste
      end
    end
    return orig_paste(lines, phase)
  end
end
