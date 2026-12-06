local dap = require("dap")
local widgets = require("dap.ui.widgets")

-- Startas med: ./gradlew bootRun --debug-jvm
dap.configurations.java = {
  {
    type = "java",
    request = "attach",
    name = "Attach (localhost:5005)",
    hostName = "127.0.0.1",
    port = 5005,
  },
}

local map = vim.keymap.set
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Brytpunkt" })
map("n", "<leader>dc", dap.continue, { desc = "Starta/fortsätt" })
map("n", "<leader>do", dap.step_over, { desc = "Steg över" })
map("n", "<leader>di", dap.step_into, { desc = "Steg in" })
map("n", "<leader>du", dap.step_out, { desc = "Steg ut" })
map("n", "<leader>dr", dap.repl.toggle, { desc = "REPL" })
map("n", "<leader>dq", dap.terminate, { desc = "Avsluta" })
map("n", "<leader>dk", widgets.hover, { desc = "Värde under markören" })
map("n", "<leader>ds", function()
  widgets.centered_float(widgets.scopes)
end, { desc = "Variabler" })
