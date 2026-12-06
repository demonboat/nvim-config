-- Downloads its diff library from GitHub on first use (:CodeDiff install)
vim.pack.add({ "https://github.com/esmuellert/codediff.nvim" })

vim.opt.diffopt:append("algorithm:histogram")

local map = vim.keymap.set
map("n", "<leader>vv", "<cmd>CodeDiff<cr>", { desc = "Changes vs HEAD" })
map("n", "<leader>vs", "<cmd>CodeDiff --staged<cr>", { desc = "Staged changes" })
map("n", "<leader>vm", "<cmd>CodeDiff main<cr>", { desc = "Changes vs main" })
map("n", "<leader>vh", "<cmd>CodeDiff history %<cr>", { desc = "File history" })
map("x", "<leader>vh", ":CodeDiff history<cr>", { desc = "History of selected lines" })
