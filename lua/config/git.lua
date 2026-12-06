vim.opt.diffopt:append("algorithm:histogram")

-- Changes in the sign column. gh/gH: stage/reset hunk (gh is also a textobject), öh/äh: previous/next hunk
local mdiff = require("mini.diff")
mdiff.setup({ view = { style = "sign" } })

-- Full diff views. codediff downloads its diff library on first use (:CodeDiff install)
local map = vim.keymap.set
map("n", "<leader>vo", mdiff.toggle_overlay, { desc = "Show changes inline" })
map("n", "<leader>vv", "<cmd>CodeDiff<cr>", { desc = "Changes vs HEAD" })
map("n", "<leader>vs", "<cmd>CodeDiff --staged<cr>", { desc = "Staged changes" })
map("n", "<leader>vm", "<cmd>CodeDiff main<cr>", { desc = "Changes vs main" })
map("n", "<leader>vh", "<cmd>CodeDiff history %<cr>", { desc = "File history" })
map("x", "<leader>vh", ":CodeDiff history<cr>", { desc = "History of selected lines" })
