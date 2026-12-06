local map = vim.keymap.set

-- ö/ä do nothing in normal mode. They take over [ and ], which only exist on the symbol layer.
-- Works with every [x/]x pair: öd/äd diagnostics, öq/äq quickfix, öb/äb buffers etc.
map({ "n", "x", "o" }, "ö", "[", { remap = true })
map({ "n", "x", "o" }, "ä", "]", { remap = true })
map({ "n", "x", "o" }, "Ö", "{")
map({ "n", "x", "o" }, "Ä", "}")
-- ` and ^ are dead keys on the Swedish layout.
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

map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Diagnostic under cursor" })

map("t", "<Esc><Esc>", [[<C-\><C-n>]])
