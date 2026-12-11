-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- The first tab, and its label: the branch checked out in nvim's startup cwd, or "main" outside
-- a git repo. Captured now so later checkouts/worktree switches don't change it.
local first_tab = vim.api.nvim_list_tabpages()[1]
local first_tab_name = vim.fn.systemlist({ "git", "-C", vim.fn.getcwd(-1, -1), "branch", "--show-current" })[1]
if vim.v.shell_error ~= 0 or not first_tab_name or first_tab_name == "" then
  first_tab_name = "main"
end

-- Positions of the terminal splits (Snacks terminals: shell, lazygit, Claude Code) shown in `tab`.
local function term_split_positions(tab)
  local ret = {}
  for _, t in ipairs(Snacks.terminal.list()) do
    if t:valid() and vim.api.nvim_win_get_tabpage(t.win) == tab and vim.api.nvim_win_get_config(t.win).relative == "" then
      ret[t.opts.position or "bottom"] = true
    end
  end
  return ret
end

-- Run `switch` (which changes tab), bringing the current tab's terminal splits (shell terminal,
-- lazygit, Claude Code) along to the new tab, at the same sizes and with focus kept. A split stays
-- behind if the new tab already has a terminal split on that side. Floats aren't moved.
local function with_term_splits(switch)
  local from_tab, from_win = vim.api.nvim_get_current_tabpage(), vim.api.nvim_get_current_win()
  local splits = {}
  for _, t in ipairs(Snacks.terminal.list()) do
    if t:valid() and t:on_current_tab() and vim.api.nvim_win_get_config(t.win).relative == "" then
      splits[#splits + 1] = {
        term = t,
        nr = vim.fn.win_id2win(t.win),
        width = vim.api.nvim_win_get_width(t.win),
        height = vim.api.nvim_win_get_height(t.win),
        focused = t.win == from_win,
      }
    end
  end
  table.sort(splits, function(a, b)
    return a.nr < b.nr -- show them again in layout order
  end)

  switch()
  local tab = vim.api.nvim_get_current_tabpage()
  if tab == from_tab or #splits == 0 then
    return
  end
  local taken, win, focus = term_split_positions(tab), vim.api.nvim_get_current_win(), nil
  vim.api.nvim_set_current_tabpage(from_tab)
  local moving = {}
  for _, s in ipairs(splits) do
    if not taken[s.term.opts.position or "bottom"] then
      s.term:hide()
      if not s.term:win_valid() then -- not hidden if it was the tab's last window
        moving[#moving + 1] = s
      end
    end
  end
  vim.api.nvim_set_current_tabpage(tab)
  for _, s in ipairs(moving) do
    s.term:show()
  end
  for _, s in ipairs(moving) do
    if s.term:win_valid() then
      local pos = s.term.opts.position
      if pos == "left" or pos == "right" then
        vim.api.nvim_win_set_width(s.term.win, s.width)
      else
        vim.api.nvim_win_set_height(s.term.win, s.height)
      end
      focus = s.focused and s.term.win or focus
    end
  end
  focus = focus or win
  if vim.api.nvim_win_is_valid(focus) then
    vim.api.nvim_set_current_win(focus)
    if vim.bo[vim.api.nvim_win_get_buf(focus)].buftype ~= "terminal" then
      vim.cmd.stopinsert() -- cancel the terminal-mode entry queued by showing a terminal
    end
  end
end

-- Go to the tab whose cwd is `dir` (e.g. a git worktree), else open a new tab with that cwd.
-- The tab is labelled (bufferline) with the directory name; the first tab gets `first_tab_name`.
-- Terminal splits come along (see above).
local function goto_dir_tab(dir)
  if not dir or dir == "" then
    return
  end
  if vim.api.nvim_tabpage_is_valid(first_tab) and not pcall(vim.api.nvim_tabpage_get_var, first_tab, "name") then
    vim.api.nvim_tabpage_set_var(first_tab, "name", first_tab_name)
  end
  local name = vim.fn.fnamemodify(dir, ":t")
  with_term_splits(function()
    for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
      if vim.fn.getcwd(-1, vim.api.nvim_tabpage_get_number(tab)) == dir then
        vim.api.nvim_set_current_tabpage(tab)
        vim.t.name = vim.t.name or name
        return
      end
    end
    vim.cmd.tabnew()
    vim.cmd.tcd(vim.fn.fnameescape(dir))
    vim.t.name = name
  end)
end

-- Snacks.lazygit, but if lazygit switched repo/worktree before quitting, go to (or open) the tab
-- for the one it ended in (lazygit writes it to $LAZYGIT_NEW_DIR_FILE on exit).
-- The autocmd is global, not buffer-local: Snacks' own TermClose handler (registered first) closes
-- the window and deletes the buffer, which would drop a buffer-local autocmd before it ran. That
-- close also runs on_close, which may schedule a focus restore; the vim.schedule below runs after
-- it, so the tab switch sticks.
local function open_lazygit(opts)
  opts = opts or {}
  local start_dir = opts.cwd or vim.fn.getcwd()
  local file = vim.fn.tempname()
  local win = Snacks.lazygit(vim.tbl_deep_extend("force", opts, { env = { LAZYGIT_NEW_DIR_FILE = file } }))
  local buf = win.buf
  vim.api.nvim_create_autocmd("TermClose", {
    callback = function(args)
      if args.buf ~= buf then
        return
      end
      vim.schedule(function()
        local ok, lines = pcall(vim.fn.readfile, file)
        os.remove(file)
        if ok and lines[1] and lines[1] ~= "" and lines[1] ~= start_dir then
          goto_dir_tab(lines[1])
        end
      end)
      return true -- delete this autocmd
    end,
  })
  return win
end

-- Lazygit in a bottom split (see `lazygit.win` in plugins/snacks.lua), in place of the terminal
-- (<leader>ft) if one is open: the terminal is hidden while lazygit runs, then shown again (at
-- the same height) with focus back where it was.
local function lazygit(opts)
  local term ---@type snacks.win?
  for _, t in ipairs(Snacks.terminal.list()) do
    if t:valid() and t:on_current_tab() then
      if type(t.cmd) == "table" and t.cmd[1] == "lazygit" then
        return t:focus() -- already open
      elseif t.cmd == nil and t.opts.position ~= "float" then
        term = term or t -- a shell terminal
      end
    end
  end
  if not term then
    return open_lazygit(opts)
  end

  local prev_win, height = vim.api.nvim_get_current_win(), vim.api.nvim_win_get_height(term.win)
  term:hide()
  return open_lazygit(vim.tbl_deep_extend("force", opts or {}, {
    win = {
      height = height,
      on_close = function(self)
        vim.schedule(function()
          if self:buf_valid() then
            return -- only hidden (e.g. moved to another tab by goto_dir_tab), not quit
          end
          term:show()
          if term:win_valid() then
            vim.api.nvim_win_set_height(term.win, height)
          end
          if vim.api.nvim_win_is_valid(prev_win) then
            vim.api.nvim_set_current_win(prev_win)
          end
        end)
      end,
    },
  }))
end

vim.keymap.set("n", "<leader>gg", function()
  lazygit({ cwd = LazyVim.root.git() })
end, { desc = "Lazygit (Root Dir)" })
vim.keymap.set("n", "<leader>gG", function()
  lazygit()
end, { desc = "Lazygit (cwd)" })

vim.keymap.set("n", "<leader>gw", function()
  local dirs = {}
  for _, line in ipairs(vim.fn.systemlist({ "git", "worktree", "list", "--porcelain" })) do
    dirs[#dirs + 1] = line:match("^worktree (.+)")
  end
  vim.ui.select(dirs, { prompt = "Worktree" }, goto_dir_tab)
end, { desc = "Switch git worktree (tab)" })
