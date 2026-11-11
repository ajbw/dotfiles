-- Consistent, low-friction completion menus (insert mode + command line).
--
-- Same keys everywhere:
--   <Tab>/<S-Tab>, <Down>/<Up>, <C-n>/<C-p>  navigate (fall through when the menu is closed)
--   <CR>       accept only an explicitly selected item; otherwise newline / run command
--   <C-y>      accept (first item if none selected)
--   <C-e>      dismiss
--   <C-space>  open the menu manually
--
-- Nothing is preselected, and the menu doesn't auto-open in prose filetypes or comments.

local prose_ft = { markdown = true, ["markdown.mdx"] = true, text = true, gitcommit = true }

local function in_comment()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local ok, node = pcall(vim.treesitter.get_node, { pos = { row - 1, math.max(col - 1, 0) } })
  while ok and node do
    if node:type():find("comment") then
      return true
    end
    node = node:parent()
  end
  return false
end

return {
  "saghen/blink.cmp",
  opts = function(_, opts)
    -- keep LazyVim's <Tab> behaviour (snippet jump / AI accept) when the menu is closed
    local tab_fallback = LazyVim.cmp.map({ "snippet_forward", "ai_nes", "ai_accept" })

    opts.keymap = {
      preset = "none",
      ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
      ["<C-e>"] = { "hide", "fallback" },
      ["<C-y>"] = { "select_and_accept", "fallback" },
      ["<CR>"] = { "accept", "fallback" },
      ["<Tab>"] = { "select_next", tab_fallback, "fallback" },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      ["<Down>"] = { "select_next", "fallback" },
      ["<Up>"] = { "select_prev", "fallback" },
      ["<C-n>"] = { "select_next", "fallback" },
      ["<C-p>"] = { "select_prev", "fallback" },
      ["<C-b>"] = { "scroll_documentation_up", "fallback" },
      ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    }

    opts.completion = vim.tbl_deep_extend("force", opts.completion or {}, {
      list = { selection = { preselect = false, auto_insert = true } },
      menu = {
        auto_show = function()
          return not prose_ft[vim.bo.filetype] and not in_comment()
        end,
      },
    })

    opts.cmdline = vim.tbl_deep_extend("force", opts.cmdline or {}, {
      keymap = {
        preset = "none",
        ["<Tab>"] = { "show_and_insert", "select_next" },
        ["<S-Tab>"] = { "show_and_insert", "select_prev" },
        ["<Down>"] = { "select_next", "fallback" },
        ["<Up>"] = { "select_prev", "fallback" },
        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<C-y>"] = { "select_and_accept" },
        ["<C-e>"] = { "cancel", "fallback" },
        ["<CR>"] = { "accept_and_enter", "fallback" },
      },
      completion = {
        -- open with <Tab>; keeps <Up>/<Down> free for history until the menu is open
        menu = { auto_show = false },
        list = { selection = { preselect = false, auto_insert = true } },
      },
    })
  end,
}
