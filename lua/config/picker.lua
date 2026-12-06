-- Loaded on first use
local function pick()
  if not _G.MiniPick then
    require("mini.pick").setup()
    require("mini.extra").setup()
  end
  return MiniPick.builtin, MiniExtra.pickers
end

local map = vim.keymap.set
map("n", "<leader>f", function()
  pick().files()
end, { desc = "Files" })
map("n", "<leader>/", function()
  pick().grep_live()
end, { desc = "Search project" })
map("n", "<leader>b", function()
  pick().buffers()
end, { desc = "Buffers" })
map("n", "<leader>h", function()
  pick().help()
end, { desc = "Help" })
map("n", "<leader>r", function()
  pick().resume()
end, { desc = "Resume last search" })

local function lsp(scope)
  return function()
    select(2, pick()).lsp({ scope = scope })
  end
end
map("n", "<leader>s", lsp("workspace_symbol_live"), { desc = "Project symbols" })
map("n", "<leader>o", lsp("document_symbol"), { desc = "File symbols" })
map("n", "<leader>R", lsp("references"), { desc = "References" })
map("n", "<leader>x", function()
  select(2, pick()).diagnostic()
end, { desc = "Project diagnostics" })
