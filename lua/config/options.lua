local o = vim.opt

o.background = "light"
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 8
o.wrap = false

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true

o.ignorecase = true
o.smartcase = true

o.undofile = true
o.swapfile = false
o.updatetime = 250
o.splitright = true
o.splitbelow = true
o.clipboard = "unnamedplus"
o.mouse = "a"

o.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
o.winborder = "rounded"

o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevel = 99

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "typescript", "javascript", "html", "htmlangular", "css", "scss", "json", "jsonc", "yaml", "lua" },
  callback = function()
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank()
  end,
})
