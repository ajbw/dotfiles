return {
  {
    "folke/snacks.nvim",
    opts = {
      lazygit = {
        win = { position = "bottom" }, -- when there's no terminal to replace (see config/keymaps.lua)
      },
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