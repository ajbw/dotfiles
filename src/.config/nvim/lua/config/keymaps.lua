-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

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
    return Snacks.lazygit(opts)
  end

  local prev_win, height = vim.api.nvim_get_current_win(), vim.api.nvim_win_get_height(term.win)
  term:hide()
  return Snacks.lazygit(vim.tbl_deep_extend("force", opts or {}, {
    win = {
      height = height,
      on_close = function()
        vim.schedule(function()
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
