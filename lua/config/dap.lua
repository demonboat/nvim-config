local dap = require("dap")
local widgets = require("dap.ui.widgets")

-- Start the app with: ./gradlew bootRun --debug-jvm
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
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<leader>dc", dap.continue, { desc = "Start/continue" })
map("n", "<leader>do", dap.step_over, { desc = "Step over" })
map("n", "<leader>di", dap.step_into, { desc = "Step into" })
map("n", "<leader>du", dap.step_out, { desc = "Step out" })
map("n", "<leader>dr", dap.repl.toggle, { desc = "REPL" })
map("n", "<leader>dq", dap.terminate, { desc = "Terminate" })
map("n", "<leader>dk", widgets.hover, { desc = "Value under cursor" })
map("n", "<leader>ds", function()
  widgets.centered_float(widgets.scopes)
end, { desc = "Scopes" })
