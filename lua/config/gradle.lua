local tasks =
  { "build", "clean", "test", "check", "bootRun", "bootJar", "dependencies", "tasks", "--refresh-dependencies" }

local function gradle(args)
  local root = vim.fs.root(0, { "gradlew", "settings.gradle", "settings.gradle.kts" })
  if not root then
    vim.notify("Inget Gradle-projekt hittat", vim.log.levels.WARN)
    return
  end
  local bin = vim.uv.fs_stat(vim.fs.joinpath(root, "gradlew")) and "./gradlew" or "gradle"
  vim.cmd("botright split | resize 15")
  vim.cmd.lcd(root)
  vim.cmd.terminal(bin .. " " .. args)
  vim.cmd.startinsert()
end

vim.api.nvim_create_user_command("Gradle", function(opts)
  gradle(opts.args)
end, {
  nargs = "+",
  complete = function(lead)
    return vim.tbl_filter(function(t)
      return t:find(lead, 1, true) == 1
    end, tasks)
  end,
})

local map = vim.keymap.set
map("n", "<leader>gr", function()
  gradle("bootRun")
end, { desc = "Gradle bootRun" })
map("n", "<leader>gb", function()
  gradle("build")
end, { desc = "Gradle build" })
map("n", "<leader>gt", function()
  gradle("test")
end, { desc = "Gradle test" })
