-- Loaded on first use, or at startup when Neovim is opened on a directory
local function files()
  if not _G.MiniFiles then
    require("mini.files").setup({
      mappings = { go_in_plus = "<CR>" },
      windows = { preview = true, width_preview = 50 },
    })
  end
  return MiniFiles
end

if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  files()
end

local map = vim.keymap.set
map("n", "-", function()
  local path = vim.api.nvim_buf_get_name(0)
  files().open(vim.uv.fs_stat(path) and path or nil)
end, { desc = "File explorer at current file" })
map("n", "<leader>-", function()
  files().open(vim.fn.getcwd())
end, { desc = "File explorer at project root" })
