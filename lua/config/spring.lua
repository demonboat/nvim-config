-- Startar bara i projekt som faktiskt använder Spring Boot
require("spring_boot").setup({
  java_cmd = require("config.java").java_bin(),
  project_filter = function(root_dir)
    return require("spring_boot.util").has_spring_boot_dependency(root_dir)
  end,
})
