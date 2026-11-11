return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        hidden = true,
        actions = {
          -- <Esc> in normal mode: close.
          -- <Esc> in insert mode: close if the query is empty, otherwise go to normal mode.
          close_if_empty = function(picker)
            if vim.fn.mode() ~= "i" or picker.input:get() == "" then
              picker:close()
            else
              vim.cmd.stopinsert()
            end
          end,
        },
        win = {
          input = {
            keys = {
              ["<Esc>"] = { "close_if_empty", mode = { "n", "i" } },
            },
          },
        },
        sources = {
          files = {
            hidden = true, -- Show hidden/dotfiles
          },
        },
      },
    },
  },
}