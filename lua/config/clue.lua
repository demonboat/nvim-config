-- Laddas sist så att alla tangenter redan finns
local clue = require("mini.clue")

clue.setup({
  triggers = {
    { mode = "n", keys = "<Leader>" },
    { mode = "x", keys = "<Leader>" },
    { mode = "n", keys = "g" },
    { mode = "x", keys = "g" },
    { mode = "n", keys = "z" },
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },
    { mode = "n", keys = "ö" },
    { mode = "n", keys = "ä" },
    { mode = "n", keys = "<C-w>" },
    { mode = "n", keys = "'" },
    { mode = "n", keys = '"' },
    { mode = "i", keys = "<C-r>" },
  },
  clues = {
    { mode = "n", keys = "<Leader>a", desc = "+Claude" },
    { mode = "n", keys = "<Leader>c", desc = "+Kod" },
    { mode = "n", keys = "<Leader>d", desc = "+Debug" },
    { mode = "n", keys = "<Leader>g", desc = "+Gradle" },
    { mode = "n", keys = "<Leader>j", desc = "+Java" },
    { mode = "n", keys = "<Leader>u", desc = "+Utseende" },
    { mode = "n", keys = "<Leader>v", desc = "+Diff/Git" },
    clue.gen_clues.g(),
    clue.gen_clues.z(),
    clue.gen_clues.square_brackets(),
    clue.gen_clues.windows(),
    clue.gen_clues.marks(),
    clue.gen_clues.registers(),
  },
  window = { delay = 400 },
})
