require("mason").setup()

local tools = {
  "jdtls",
  "java-debug-adapter",
  "java-test",
  "vscode-spring-boot-tools",
  "checkstyle",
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
  "prettier",
  "tree-sitter-cli",
}

-- Runs after startup so it never slows it down
vim.defer_fn(function()
  local registry = require("mason-registry")
  registry.refresh(function()
    for _, name in ipairs(tools) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok and not pkg:is_installed() then
        pkg:install({}, function(success)
          if success and name == "tree-sitter-cli" then
            vim.schedule(require("config.treesitter").install)
          end
        end)
      end
    end
  end)
end, 100)
