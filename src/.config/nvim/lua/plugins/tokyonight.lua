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
        -- Inline `code` in markdown: default (blue on terminal_black) is a bright
        -- slab with low text contrast; drop the bg so it sits on the normal bg.
        hl["@markup.raw.markdown_inline"] = {
          fg = c.blue,
        }
      end,
    },
  },
}
