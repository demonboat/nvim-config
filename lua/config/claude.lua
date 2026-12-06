-- Requires claude (Claude Code CLI) in PATH. Starts on first use.
local started = false

local function claude(cmd)
  return function()
    if not started then
      started = true
      require("claudecode").setup({
        terminal = {
          provider = "native",
          split_side = "right",
          split_width_percentage = 0.35,
        },
      })
    end
    if vim.fn.mode():find("[vV\22]") then
      vim.cmd("normal! \27") -- leave visual mode so '< and '> are set
      vim.cmd("'<,'>" .. cmd)
    else
      vim.cmd(cmd)
    end
  end
end

local map = vim.keymap.set
map("n", "<leader>ac", claude("ClaudeCode"), { desc = "Toggle Claude" })
map("n", "<leader>af", claude("ClaudeCodeFocus"), { desc = "Focus Claude" })
map("n", "<leader>ar", claude("ClaudeCode --resume"), { desc = "Resume session" })
map("n", "<leader>aC", claude("ClaudeCode --continue"), { desc = "Continue last session" })
map("n", "<leader>ab", claude("ClaudeCodeAdd %"), { desc = "Add file" })
map("x", "<leader>as", claude("ClaudeCodeSend"), { desc = "Send selection" })
map("n", "<leader>aa", claude("ClaudeCodeDiffAccept"), { desc = "Accept change" })
map("n", "<leader>ad", claude("ClaudeCodeDiffDeny"), { desc = "Reject change" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "minifiles",
  callback = function(ev)
    map("n", "<leader>as", claude("ClaudeCodeTreeAdd"), { buffer = ev.buf, desc = "Add file" })
  end,
})
