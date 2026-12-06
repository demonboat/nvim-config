vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { source = true },
})

vim.lsp.config("html", {
  filetypes = { "html", "htmlangular" },
})

-- Only start in Angular projects (angular.json/nx.json)
vim.lsp.config("angularls", {
  workspace_required = true,
})

vim.lsp.config("kotlin_lsp", {
  cmd = { "kotlin-lsp", "--stdio" },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
    },
  },
})

-- jdtls is started by ftplugin/java.lua via nvim-jdtls
vim.lsp.enable({
  "vtsls",
  "angularls",
  "eslint",
  "html",
  "cssls",
  "jsonls",
  "yamlls",
  "gradle_ls",
  "kotlin_lsp",
  "dockerls",
  "lua_ls",
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    -- The rest is built in: K, grn, gra, grr, gri, grt, gO, <C-s>
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
  end,
})

-- <C-Space> opens completion manually
vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get)
