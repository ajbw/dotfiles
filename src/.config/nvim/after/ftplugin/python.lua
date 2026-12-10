local dir = vim.fn.expand("%:p")
local notebooks_dir = string.lower(vim.env.HOME .. "/notebooks")
if string.find(string.lower(dir), notebooks_dir, 1, true) then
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
