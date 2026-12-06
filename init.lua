-- Requires Neovim 0.12+
vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.plugins")
require("config.mason")
require("config.theme")
require("config.treesitter")
require("config.lsp")
require("config.hover")
require("config.imports")
require("config.spring")
require("config.git")
require("config.picker")
require("config.explorer")
require("config.claude")
require("config.dap")
require("config.format")
require("config.gradle")
require("config.checkstyle")
require("config.statusline")
require("config.clue") -- last, so every mapping already exists
