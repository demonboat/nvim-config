-- Every plugin lives here. Versions are pinned in nvim-pack-lock.json; update with :lua vim.pack.update()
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
  gh("neovim/nvim-lspconfig"), -- only server configs (lsp/*.lua), no setup needed
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("mfussenegger/nvim-jdtls"),
  gh("mfussenegger/nvim-dap"),
  gh("JavaHello/spring-boot.nvim"),
  gh("nvim-mini/mini.pick"),
  gh("nvim-mini/mini.extra"),
  gh("nvim-mini/mini.files"),
  gh("nvim-mini/mini.diff"),
  gh("nvim-mini/mini.clue"),
  gh("esmuellert/codediff.nvim"),
  gh("coder/claudecode.nvim"),
  gh("EdenEast/nightfox.nvim"),
})
