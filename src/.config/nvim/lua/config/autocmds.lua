-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Hard wrap: set textwidth from project config.
-- Precedence: .editorconfig max_line_length > nearest formatter config > 100.

local default_width = 100

local js_ft = {
  "javascript", "typescript", "javascriptreact", "typescriptreact",
  "vue", "svelte", "astro", "json", "jsonc", "css", "scss", "html", "markdown", "yaml",
}
local py_ft = { "python" }

-- matches printWidth in JSON, JSON5, YAML, TOML and JS/TS config objects
local prettier = { pat = "printWidth[\"']?%s*[:=]%s*(%d+)", ft = js_ft }
local line_width = { pat = "\"lineWidth\"%s*:%s*(%d+)", ft = js_ft }
local line_length = { pat = "line%-length%s*=%s*(%d+)", ft = py_ft }

local sources = {
  -- Prettier
  [".prettierrc"] = prettier,
  [".prettierrc.json"] = prettier,
  [".prettierrc.json5"] = prettier,
  [".prettierrc.yaml"] = prettier,
  [".prettierrc.yml"] = prettier,
  [".prettierrc.toml"] = prettier,
  [".prettierrc.js"] = prettier,
  [".prettierrc.cjs"] = prettier,
  [".prettierrc.mjs"] = prettier,
  [".prettierrc.ts"] = prettier,
  ["prettier.config.js"] = prettier,
  ["prettier.config.cjs"] = prettier,
  ["prettier.config.mjs"] = prettier,
  ["prettier.config.ts"] = prettier,
  ["package.json"] = prettier, -- "prettier": { "printWidth": ... }
  -- oxfmt (Oxc formatter)
  [".oxfmtrc.json"] = prettier,
  [".oxfmtrc.jsonc"] = prettier,
  -- Biome
  ["biome.json"] = line_width,
  ["biome.jsonc"] = line_width,
  -- dprint
  ["dprint.json"] = line_width,
  [".dprint.json"] = line_width,
  -- Deno
  ["deno.json"] = line_width,
  ["deno.jsonc"] = line_width,
  -- Python
  ["ruff.toml"] = line_length,
  [".ruff.toml"] = line_length,
  ["pyproject.toml"] = line_length,
}

local function detect_width(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" then
    return
  end
  local ft = vim.bo[buf].filetype
  local root = vim.fs.root(buf, ".git")

  local found = vim.fs.find(vim.tbl_keys(sources), {
    path = vim.fs.dirname(path),
    upward = true,
    stop = root and vim.fs.dirname(root) or nil, -- search up to and including the git root
    limit = math.huge,
  }) -- nearest directory first

  for _, f in ipairs(found) do
    local src = sources[vim.fs.basename(f)]
    if vim.tbl_contains(src.ft, ft) then
      local ok, lines = pcall(vim.fn.readfile, f)
      if ok then
        local width = table.concat(lines, "\n"):match(src.pat)
        if width then
          return tonumber(width)
        end
      end
    end
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("hard_wrap", { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then
      return -- skip special buffers (help, terminals, pickers, etc.)
    end
    vim.opt_local.formatoptions:append("tc")
    vim.schedule(function() -- run after EditorConfig has applied
      if not vim.api.nvim_buf_is_valid(ev.buf) then
        return
      end
      local ec = vim.b[ev.buf].editorconfig
      if ec and ec.max_line_length then
        return -- .editorconfig wins
      end
      vim.bo[ev.buf].textwidth = detect_width(ev.buf) or default_width
    end)
  end,
})
