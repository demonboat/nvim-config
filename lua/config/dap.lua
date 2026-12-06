-- Loaded on first use
local function dap()
  local d = require("dap")
  -- Start the app with: ./gradlew bootRun --debug-jvm
  d.configurations.java = d.configurations.java
    or {
      {
        type = "java",
        request = "attach",
        name = "Attach (localhost:5005)",
        hostName = "127.0.0.1",
        port = 5005,
      },
    }
  return d
end

local function widgets()
  return require("dap.ui.widgets")
end

local map = vim.keymap.set
map("n", "<leader>db", function()
  dap().toggle_breakpoint()
end, { desc = "Toggle breakpoint" })
map("n", "<leader>dc", function()
  dap().continue()
end, { desc = "Start/continue" })
map("n", "<leader>do", function()
  dap().step_over()
end, { desc = "Step over" })
map("n", "<leader>di", function()
  dap().step_into()
end, { desc = "Step into" })
map("n", "<leader>du", function()
  dap().step_out()
end, { desc = "Step out" })
map("n", "<leader>dr", function()
  dap().repl.toggle()
end, { desc = "REPL" })
map("n", "<leader>dq", function()
  dap().terminate()
end, { desc = "Terminate" })
map("n", "<leader>dk", function()
  widgets().hover()
end, { desc = "Value under cursor" })
map("n", "<leader>ds", function()
  widgets().centered_float(widgets().scopes)
end, { desc = "Scopes" })
