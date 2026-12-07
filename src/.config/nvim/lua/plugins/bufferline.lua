-- Top line: buffers on the left; tab pages on the right whenever there's more than one tab
-- (labelled with `vim.t.name` if set, e.g. the worktree name from <leader>gw, else the tab number).
return {
  "akinsho/bufferline.nvim",
  opts = {
    options = {
      always_show_bufferline = true,
      show_tab_indicators = true,
    },
  },
}
