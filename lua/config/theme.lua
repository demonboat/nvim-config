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

vim.cmd.colorscheme(vim.o.background == "light" and "dayfox" or "nightfox")
