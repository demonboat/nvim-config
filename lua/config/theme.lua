vim.pack.add({ "https://github.com/EdenEast/nightfox.nvim" })

-- IntelliJ-lik stil, samma som i dotfiles
require("nightfox").setup({
  options = {
    styles = {
      comments = "italic",
      keywords = "bold",
      types = "bold",
    },
  },
  groups = {
    all = {
      ["@parameter"] = { style = "italic" },
      ["@variable.parameter"] = { style = "italic" },
      ["@attribute"] = { style = "bold" },
      ["@constant.builtin"] = { style = "italic" },
      ["@variable.builtin"] = { style = "italic" },
    },
  },
})

-- Senaste valet sparas så att det gäller nästa start också
local state_file = vim.fn.stdpath("state") .. "/background"

local function apply(bg)
  vim.o.background = bg
  vim.cmd.colorscheme(bg == "light" and "dayfox" or "nightfox")
end

local saved = vim.fn.filereadable(state_file) == 1 and vim.fn.readfile(state_file)[1]
apply(saved or vim.o.background)

vim.keymap.set("n", "<leader>ut", function()
  local bg = vim.o.background == "light" and "dark" or "light"
  apply(bg)
  vim.fn.writefile({ bg }, state_file)
end, { desc = "Växla ljust/mörkt tema" })
