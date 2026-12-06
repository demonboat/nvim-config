-- Runs checkstyle when a Java file is opened or saved. The project's config/checkstyle/checkstyle.xml wins over java-style/.
local ns = vim.api.nvim_create_namespace("checkstyle")

local severity = {
  ERROR = vim.diagnostic.severity.ERROR,
  WARN = vim.diagnostic.severity.WARN,
  INFO = vim.diagnostic.severity.INFO,
}

local function config_file(buf)
  local root = vim.fs.root(buf, { "settings.gradle", "settings.gradle.kts", "pom.xml", ".git" })
  local project = root and vim.fs.joinpath(root, "config", "checkstyle", "checkstyle.xml")
  if project and vim.uv.fs_stat(project) then
    return project
  end
  return vim.fs.joinpath(vim.fn.stdpath("config"), "java-style", "checkstyle.xml")
end

local function run(buf)
  if vim.fn.executable("checkstyle") == 0 then
    return
  end
  local file = vim.api.nvim_buf_get_name(buf)
  vim.system({ "checkstyle", "-c", config_file(buf), file }, { text = true }, function(res)
    local diagnostics = {}
    for line in res.stdout:gmatch("[^\n]+") do
      local level, lnum, col, msg = line:match("^%[(%u+)%] .-:(%d+):?(%d*): (.*)$")
      if level then
        table.insert(diagnostics, {
          lnum = tonumber(lnum) - 1,
          col = math.max((tonumber(col) or 1) - 1, 0),
          severity = severity[level] or vim.diagnostic.severity.WARN,
          message = msg,
          source = "checkstyle",
        })
      end
    end
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(buf) then
        vim.diagnostic.set(ns, buf, diagnostics)
      end
    end)
  end)
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  pattern = "*.java",
  callback = function(ev)
    run(ev.buf)
  end,
})
