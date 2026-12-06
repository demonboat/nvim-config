local M = {}

local parsers = {
  "java",
  "groovy",
  "kotlin",
  "properties",
  "xml",
  "typescript",
  "javascript",
  "tsx",
  "angular",
  "html",
  "css",
  "scss",
  "json",
  "yaml",
  "toml",
  "bash",
  "diff",
  "gitcommit",
  "regex",
}

-- Needs tree-sitter-cli from Mason. Only touches nvim-treesitter when a parser is missing.
function M.install()
  local missing = vim.tbl_filter(function(lang)
    return #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".so", false) == 0
  end, parsers)
  if #missing > 0 and vim.fn.executable("tree-sitter") == 1 then
    require("nvim-treesitter").install(missing)
  end
end

vim.defer_fn(M.install, 100)

-- Regex syntax only loads where treesitter has no parser
vim.cmd("syntax manual")
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    else
      vim.bo[ev.buf].syntax = ev.match
    end
  end,
})

return M
