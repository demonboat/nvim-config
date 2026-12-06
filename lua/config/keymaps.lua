local map = vim.keymap.set

-- ö/ä används inte i normal-läge. De tar över [ och ], som bara finns på symbol-lagret.
-- Fungerar med alla [x/]x-par: öd/äd diagnostik, öq/äq quickfix, öb/äb buffertar osv.
map({ "n", "x", "o" }, "ö", "[", { remap = true })
map({ "n", "x", "o" }, "ä", "]", { remap = true })
map({ "n", "x", "o" }, "Ö", "{")
map({ "n", "x", "o" }, "Ä", "}")
-- ` och ^ är dödtangenter på svenskt layout.
map({ "n", "x", "o" }, "å", "`")
map({ "n", "x", "o" }, "Å", "^")

map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>")
map("n", "<leader>q", "<cmd>quit<cr>")

map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

map("x", "<", "<gv")
map("x", ">", ">gv")

map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Diagnostik under markören" })
map("n", "<leader>x", vim.diagnostic.setqflist, { desc = "Alla diagnostiker i quickfix" })

map("t", "<Esc><Esc>", [[<C-\><C-n>]])
