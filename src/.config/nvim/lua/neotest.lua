return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "antoinemadec/FixCursorHold.nvim",
    "nvim-treesitter/nvim-treesitter",
    "marilari88/neotest-vitest",
  },
  opts = {
    adapters = {
      require("neotest-vitest")({
        cwd = function(testFilePath)
          return vim.fs.root(testFilePath, "node_modules")
        end,
        filter_dir = function(name, rel_path, root)
          return name ~= "node_modules"
        end,
      }),
    },
  },
}
