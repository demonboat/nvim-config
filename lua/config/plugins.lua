local gh = function(repo)
  return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({
  gh("mason-org/mason.nvim"),
  gh("neovim/nvim-lspconfig"), -- bara server-configs (lsp/*.lua), ingen setup behövs
  gh("mfussenegger/nvim-jdtls"),
  gh("mfussenegger/nvim-dap"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("nvim-mini/mini.pick"),
  gh("nvim-mini/mini.files"),
  gh("nvim-mini/mini.extra"),
  gh("nvim-mini/mini.diff"),
  gh("nvim-mini/mini.clue"),
  gh("JavaHello/spring-boot.nvim"),
})

require("mason").setup()

-- Treesitter ------------------------------------------------------------------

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

-- tree-sitter-cli kommer från Mason. Är den inte installerad än körs detta igen när den är klar.
function _G.install_parsers()
  if vim.fn.executable("tree-sitter") == 1 then
    require("nvim-treesitter").install(parsers)
  end
end
vim.schedule(_G.install_parsers)

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- Mason-paket -----------------------------------------------------------------

local tools = {
  "jdtls",
  "java-debug-adapter",
  "java-test",
  "gradle-language-server",
  "kotlin-lsp",
  "dockerfile-language-server",
  "angular-language-server",
  "vtsls",
  "eslint-lsp",
  "html-lsp",
  "css-lsp",
  "json-lsp",
  "yaml-language-server",
  "lua-language-server",
  "vscode-spring-boot-tools",
  "checkstyle",
  "prettier",
  "tree-sitter-cli",
}

local registry = require("mason-registry")
registry.refresh(function()
  for _, name in ipairs(tools) do
    local ok, pkg = pcall(registry.get_package, name)
    if ok and not pkg:is_installed() then
      pkg:install({}, function(success)
        if success and name == "tree-sitter-cli" then
          vim.schedule(_G.install_parsers)
        end
      end)
    end
  end
end)

-- Picker ----------------------------------------------------------------------

local pick = require("mini.pick")
pick.setup()

local map = vim.keymap.set
map("n", "<leader>f", pick.builtin.files, { desc = "Filer" })
map("n", "<leader>/", pick.builtin.grep_live, { desc = "Sök i projektet" })
map("n", "<leader>b", pick.builtin.buffers, { desc = "Buffertar" })
map("n", "<leader>h", pick.builtin.help, { desc = "Hjälp" })
map("n", "<leader>r", pick.builtin.resume, { desc = "Senaste sökningen" })

local extra = require("mini.extra")
extra.setup()
map("n", "<leader>s", function()
  extra.pickers.lsp({ scope = "workspace_symbol_live" })
end, { desc = "Symboler i projektet" })
map("n", "<leader>o", function()
  extra.pickers.lsp({ scope = "document_symbol" })
end, { desc = "Symboler i filen" })
map("n", "<leader>R", function()
  extra.pickers.lsp({ scope = "references" })
end, { desc = "Referenser" })
map("n", "<leader>x", function()
  extra.pickers.diagnostic()
end, { desc = "Diagnostik i projektet" })

-- Git-ändringar i kanten ------------------------------------------------------

-- gh/gH: stage:a/ångra ändring (gh också textobjekt), öh/äh: förra/nästa ändring
local mdiff = require("mini.diff")
mdiff.setup({ view = { style = "sign" } })
map("n", "<leader>vo", mdiff.toggle_overlay, { desc = "Visa ändringar inline" })

-- Filträd ---------------------------------------------------------------------

local files = require("mini.files")
files.setup({
  mappings = {
    go_in_plus = "<CR>",
  },
  windows = { preview = true, width_preview = 50 },
})

map("n", "-", function()
  local path = vim.api.nvim_buf_get_name(0)
  files.open(vim.uv.fs_stat(path) and path or nil)
end, { desc = "Filträd vid aktuell fil" })
map("n", "<leader>-", function()
  files.open(vim.fn.getcwd())
end, { desc = "Filträd i projektroten" })
