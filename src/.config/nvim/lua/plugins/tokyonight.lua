return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      dim_inactive = true,
      terminal_colors = true,
      on_highlights = function(hl, c)
        hl.WinSeparator = {
          bg = c.bg_light,
          fg = c.fg_light,
        }
      end,
    },
  },
}
