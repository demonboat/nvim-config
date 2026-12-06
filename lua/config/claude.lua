-- Requires claude (Claude Code CLI) in PATH
vim.pack.add({ "https://github.com/coder/claudecode.nvim" })

require("claudecode").setup({
  terminal = {
    provider = "native",
    split_side = "right",
    split_width_percentage = 0.35,
  },
})

local map = vim.keymap.set
map("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Focus Claude" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>", { desc = "Resume session" })
map("n", "<leader>aC", "<cmd>ClaudeCode --continue<cr>", { desc = "Continue last session" })
map("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Add file" })
map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Send selection" })
map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Accept change" })
map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Reject change" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "minifiles",
  callback = function(ev)
    map("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", { buffer = ev.buf, desc = "Add file" })
  end,
})
