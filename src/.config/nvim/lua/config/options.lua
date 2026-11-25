-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.g.autoformat = false
vim.opt.title = true

-- Child processes (lazygit, :terminal, gh) need ~/bin (nvim-split-wait, gh-editor, pbcopy) even
-- when nvim wasn't started from a login shell (e.g. in a devcontainer)
local bin = vim.fn.expand("~/bin")
if not vim.tbl_contains(vim.split(vim.env.PATH or "", ":", { plain = true }), bin) then
  vim.env.PATH = bin .. ":" .. (vim.env.PATH or "")
end

-- git run from inside nvim (lazygit, :terminal): edit commit messages in a split on the right of
-- the parent nvim, and wait until the buffer is closed (:wq closes the split and wipes the buffer).
-- nvim-split-wait uses nvr if installed, otherwise nvim's own RPC.
vim.env.GIT_EDITOR = "nvim-split-wait +'setlocal bufhidden=wipe'"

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
