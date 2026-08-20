return {
  "Vigemus/iron.nvim",
  config = function()
    local iron = require("iron.core")
    local view = require("iron.view")
    local common = require("iron.fts.common")
    iron.setup({
      config = {
        repl_definition = {
          typescript = {
            command = { "node" }
          },
          python = {
            command = { "ipython", "--no-autoindent" },
            format = common.bracketed_paste_python,
            env = {PYTHON_BASIC_REPL = "1"} --this is needed for python3.13 and up.
          },
        },
        repl_open_cmd = {
          view.split.vertical.rightbelow("%40"), -- cmd_1: open a repl to the right
          view.split.rightbelow("%25")  -- cmd_2: open a repl below
        },
      },
    })
  end
}
