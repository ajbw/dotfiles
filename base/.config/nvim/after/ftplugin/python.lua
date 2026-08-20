local dir = vim.fn.expand("%:p")
if (string.match(string.lower(dir), "/Users/alexandra/notebooks")) then
  local nn = require "notebook-navigator"
  nn.setup({
    activate_hydra_keys = "<leader>h",
    syntax_highlight = true,
    cell_markers = {
      typescript = '// %%',
      javascript = '// %%',
      bash = '# %%',
      python = '# %%',
    },
  })
end
