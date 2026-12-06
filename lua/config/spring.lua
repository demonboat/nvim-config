-- Set up the first time a Java, YAML or properties file opens. The server only starts in Spring Boot projects.
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "java", "yaml", "jproperties" },
  once = true,
  callback = vim.schedule_wrap(function()
    require("spring_boot").setup({
      java_cmd = require("config.java").java_bin(),
      project_filter = function(root_dir)
        return require("spring_boot.util").has_spring_boot_dependency(root_dir)
      end,
    })
  end),
})
