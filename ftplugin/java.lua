-- Deferred so the file shows up before jdtls (and the JDK scan) starts
local buf = vim.api.nvim_get_current_buf()
vim.schedule(function()
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_call(buf, require("config.java").start)
  end
end)
