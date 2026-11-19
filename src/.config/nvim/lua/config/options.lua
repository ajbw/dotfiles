-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.g.autoformat = false
vim.opt.title = true

-- git run from inside nvim (lazygit, :terminal): edit commit messages in a split on the right of
-- the parent nvim, and wait until the buffer is closed (:wq closes the split and wipes the buffer)
vim.env.GIT_EDITOR = "nvr -cc 'botright vsplit' --remote-wait +'setlocal bufhidden=wipe'"

vim.lsp.enable('oxfmt')

vim.g.clipboard = {
  name = "osc52",
  copy = {
    ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
    ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
  },
  paste = {
    ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
    ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
  },
}
