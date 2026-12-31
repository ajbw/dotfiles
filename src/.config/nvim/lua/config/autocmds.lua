-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Hard wrap: set textwidth from project config.
-- Precedence: .editorconfig max_line_length > nearest formatter config > 100.
-- Markdown isn't wrapped while typing (only by gq).

local default_width = 100

local js_ft = {
  "javascript", "typescript", "javascriptreact", "typescriptreact",
  "vue", "svelte", "astro", "json", "jsonc", "css", "scss", "html", "markdown", "yaml",
}
local py_ft = { "python" }

-- matches printWidth in JSON, JSON5, YAML, TOML and JS/TS config objects
local prettier = { pat = "printWidth[\"']?%s*[:=]%s*(%d+)", ft = js_ft }
local line_width = { pat = "\"lineWidth\"%s*:%s*(%d+)", ft = js_ft }
local line_length = { pat = "line%-length%s*=%s*(%d+)", ft = py_ft }

local sources = {
  -- Prettier
  [".prettierrc"] = prettier,
  [".prettierrc.json"] = prettier,
  [".prettierrc.json5"] = prettier,
  [".prettierrc.yaml"] = prettier,
  [".prettierrc.yml"] = prettier,
  [".prettierrc.toml"] = prettier,
  [".prettierrc.js"] = prettier,
  [".prettierrc.cjs"] = prettier,
  [".prettierrc.mjs"] = prettier,
  [".prettierrc.ts"] = prettier,
  ["prettier.config.js"] = prettier,
  ["prettier.config.cjs"] = prettier,
  ["prettier.config.mjs"] = prettier,
  ["prettier.config.ts"] = prettier,
  ["package.json"] = prettier, -- "prettier": { "printWidth": ... }
  -- oxfmt (Oxc formatter)
  [".oxfmtrc.json"] = prettier,
  [".oxfmtrc.jsonc"] = prettier,
  -- Biome
  ["biome.json"] = line_width,
  ["biome.jsonc"] = line_width,
  -- dprint
  ["dprint.json"] = line_width,
  [".dprint.json"] = line_width,
  -- Deno
  ["deno.json"] = line_width,
  ["deno.jsonc"] = line_width,
  -- Python
  ["ruff.toml"] = line_length,
  [".ruff.toml"] = line_length,
  ["pyproject.toml"] = line_length,
}

local function detect_width(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" then
    return
  end
  local ft = vim.bo[buf].filetype
  local root = vim.fs.root(buf, ".git")

  local found = vim.fs.find(vim.tbl_keys(sources), {
    path = vim.fs.dirname(path),
    upward = true,
    stop = root and vim.fs.dirname(root) or nil, -- search up to and including the git root
    limit = math.huge,
  }) -- nearest directory first

  for _, f in ipairs(found) do
    local src = sources[vim.fs.basename(f)]
    if vim.tbl_contains(src.ft, ft) then
      local ok, lines = pcall(vim.fn.readfile, f)
      if ok then
        local width = table.concat(lines, "\n"):match(src.pat)
        if width then
          return tonumber(width)
        end
      end
    end
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("hard_wrap", { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then
      return -- skip special buffers (help, terminals, pickers, etc.)
    end
    if vim.tbl_contains({ "gitcommit", "gitrebase" }, ev.match) then
      return -- keep the ftplugin's settings (textwidth=72 for commit messages)
    end
    vim.opt_local.formatoptions:append("tc")
    vim.schedule(function() -- run after EditorConfig has applied
      if not vim.api.nvim_buf_is_valid(ev.buf) then
        return
      end
      if vim.b[ev.buf].hard_wrap == false then
        return -- opted out (e.g. gh PR bodies, see gh/config.yml)
      end
      if ev.match == "markdown" then
        -- no auto-wrap while typing (one sentence per line, soft-wrapped); textwidth is still set
        -- below, for gq. Removed here, after the ftplugin (and LazyVim) add "t".
        vim.bo[ev.buf].formatoptions = vim.bo[ev.buf].formatoptions:gsub("t", "")
      end
      local ec = vim.b[ev.buf].editorconfig
      if ec and ec.max_line_length then
        return -- .editorconfig wins
      end
      vim.bo[ev.buf].textwidth = detect_width(ev.buf) or default_width
    end)
  end,
})

-- Commit messages opened in a split from a terminal (lazygit etc.; GIT_EDITOR in options.lua):
-- when the buffer is wiped (:wq), return to that terminal's window.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("git_editor_return", { clear = true }),
  pattern = { "gitcommit", "gitrebase" },
  callback = function(ev)
    local from = vim.fn.win_getid(vim.fn.winnr("#"))
    if from == 0 or vim.bo[vim.api.nvim_win_get_buf(from)].buftype ~= "terminal" then
      return
    end
    vim.api.nvim_create_autocmd("BufWipeout", {
      buffer = ev.buf,
      once = true,
      callback = function()
        vim.schedule(function()
          if vim.api.nvim_win_is_valid(from) then
            vim.api.nvim_set_current_win(from)
          end
        end)
      end,
    })
  end,
})

-- :Unwrap: join hard-wrapped markdown paragraphs into one line each.
-- Leaves code fences, headings, tables, HTML, blockquotes, thematic breaks and hard line
-- breaks alone; list items start a new line, and their continuation lines are joined in.
-- Paragraphs made up only of bare URLs and/or trailers (`Token: value`) are left alone too.
local scissors = "^%-+ >8 %-+$" -- gh/git: everything below is ignored

local function is_block_start(line)
  return line:match("^%s*[-*+]%s") -- bullet
    or line:match("^%s*%d+[.)]%s") -- ordered list
    or line:match("^%s*#") -- heading
    or line:match("^%s*>") -- blockquote
    or line:match("^%s*|") -- table
    or line:match("^%s*<") -- HTML / comment
    or line:match("^%s*[-=*_]+%s*$") -- thematic break / setext underline
end

local function is_verbatim_line(line)
  return line:match("^%s*<?https?://%S+>?%s*$") or line:match("^[%w-]+: ")
end

-- If the paragraph starting at lines[i] is all verbatim lines, return its last index.
local function verbatim_end(lines, i)
  local j = i
  while lines[j] and not lines[j]:match("^%s*$") and not lines[j]:match(scissors) do
    if not is_verbatim_line(lines[j]) then
      return nil
    end
    j = j + 1
  end
  return j - 1
end

-- With `title`, the first line is a title (as in `gh pr create --editor`): it's kept on its
-- own and separated from the body by a blank line.
local function unwrap(buf, title)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local out, in_fence, joinable, verbatim_until = {}, false, false, 0
  local first = 1
  if title and #lines > 0 then
    out = { lines[1] }
    if lines[2] and not lines[2]:match("^%s*$") then
      table.insert(out, "")
    end
    first = 2
  end
  for i = first, #lines do
    local line = lines[i]
    if not in_fence and i > verbatim_until and (i == first or lines[i - 1]:match("^%s*$")) then
      verbatim_until = verbatim_end(lines, i) or verbatim_until
    end
    if line:match(scissors) then
      vim.list_extend(out, lines, i)
      break
    elseif line:match("^%s*```") or line:match("^%s*~~~") then
      in_fence = not in_fence
      table.insert(out, line)
      joinable = false
    elseif in_fence or line:match("^%s*$") or i <= verbatim_until then
      table.insert(out, line)
      joinable = false
    elseif joinable and not is_block_start(line) then
      out[#out] = out[#out] .. " " .. vim.trim(line)
    else
      table.insert(out, line)
      joinable = not (line:match("^%s*#") or line:match("^%s*|") or line:match("^%s*<")
        or line:match("^%s*>") or line:match("^%s*[-=*_]+%s*$"))
    end
    -- hard line break (two trailing spaces or a trailing backslash): don't join the next line
    if out[#out]:match("  $") or out[#out]:match("\\$") then
      joinable = false
    end
  end
  if not vim.deep_equal(lines, out) then
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, out)
  end
end

vim.api.nvim_create_user_command("Unwrap", function(opts)
  unwrap(0, opts.bang)
end, {
  bang = true,
  bar = true,
  desc = "Join hard-wrapped markdown paragraphs into single lines (!: first line is a title)",
})

-- :DiffWith {file}: diff the current buffer against an unwrapped, read-only scratch copy of
-- {file} in a split to the right (e.g. a PR body regenerated from commits; see gh-pr-edit).
-- Take hunks with :diffget / do, or everything with :DiffGetAll. The copy is closed when the
-- current buffer is unloaded.
vim.api.nvim_create_user_command("DiffWith", function(opts)
  local ok, lines = pcall(vim.fn.readfile, opts.args)
  if not ok then
    vim.notify("DiffWith: can't read " .. opts.args, vim.log.levels.ERROR)
    return
  end
  local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()

  vim.cmd("rightbelow vnew")
  local copy = vim.api.nvim_get_current_buf()
  vim.bo[copy].buftype = "nofile"
  vim.bo[copy].bufhidden = "wipe"
  vim.bo[copy].swapfile = false
  vim.api.nvim_buf_set_name(copy, ("%s [%d]"):format(vim.fs.basename(opts.args), copy))
  vim.api.nvim_buf_set_lines(copy, 0, -1, false, lines)
  vim.bo[copy].filetype = vim.bo[buf].filetype
  unwrap(copy)
  vim.bo[copy].modifiable = false

  for _, w in ipairs({ vim.api.nvim_get_current_win(), win }) do
    vim.api.nvim_win_call(w, function()
      vim.cmd.diffthis()
      vim.wo.wrap = true -- one line per paragraph, so wrap despite diff mode
    end)
  end
  vim.api.nvim_set_current_win(win)

  -- :%diffget can miss lines added after the last line, so replace wholesale explicitly
  vim.api.nvim_buf_create_user_command(buf, "DiffGetAll", function()
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.api.nvim_buf_get_lines(copy, 0, -1, false))
  end, { desc = "Replace the buffer with the :DiffWith copy" })

  vim.api.nvim_create_autocmd("BufUnload", {
    buffer = buf,
    once = true,
    callback = function()
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(copy) then
          vim.api.nvim_buf_delete(copy, { force = true })
        end
      end)
    end,
  })
end, { nargs = 1, complete = "file", desc = "Diff the current buffer against a copy of a file" })
