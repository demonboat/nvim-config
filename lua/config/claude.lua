-- Kräver att claude (Claude Code CLI) finns i PATH
vim.pack.add({ "https://github.com/coder/claudecode.nvim" })

require("claudecode").setup({
  terminal = {
    provider = "native",
    split_side = "right",
    split_width_percentage = 0.35,
  },
})

local map = vim.keymap.set
map("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Claude av/på" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Fokusera Claude" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>", { desc = "Återuppta session" })
map("n", "<leader>aC", "<cmd>ClaudeCode --continue<cr>", { desc = "Fortsätt senaste" })
map("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Lägg till filen" })
map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Skicka markeringen" })
map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Godkänn ändring" })
map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Avvisa ändring" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "minifiles",
  callback = function(ev)
    map("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", { buffer = ev.buf, desc = "Lägg till filen" })
  end,
})
