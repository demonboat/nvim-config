-- Laddar ner sitt diff-bibliotek från GitHub första gången (:CodeDiff install)
vim.pack.add({ "https://github.com/esmuellert/codediff.nvim" })

vim.opt.diffopt:append("algorithm:histogram")

local map = vim.keymap.set
map("n", "<leader>vv", "<cmd>CodeDiff<cr>", { desc = "Ändringar mot HEAD" })
map("n", "<leader>vs", "<cmd>CodeDiff --staged<cr>", { desc = "Stage:ade ändringar" })
map("n", "<leader>vm", "<cmd>CodeDiff main<cr>", { desc = "Ändringar mot main" })
map("n", "<leader>vh", "<cmd>CodeDiff history %<cr>", { desc = "Historik för filen" })
map("x", "<leader>vh", ":CodeDiff history<cr>", { desc = "Historik för markerade rader" })
