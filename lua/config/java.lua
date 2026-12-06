local M = {}

local home = vim.env.HOME
local is_mac = vim.uv.os_uname().sysname == "Darwin"

local jdk_globs = {
  home .. "/.sdkman/candidates/java/*",
  home .. "/.local/share/mise/installs/java/*",
  home .. "/.asdf/installs/java/*",
  home .. "/.jdks/*",
  "/usr/lib/jvm/*",
  "/Library/Java/JavaVirtualMachines/*/Contents/Home",
  home .. "/Library/Java/JavaVirtualMachines/*/Contents/Home",
}

local function read_version(jdk)
  local f = io.open(jdk .. "/release")
  if not f then
    return nil
  end
  local text = f:read("*a")
  f:close()
  local v = text:match('JAVA_VERSION="([^"]+)"')
  if not v then
    return nil
  end
  local major, minor = v:match("^(%d+)%.?(%d*)")
  major = tonumber(major)
  if major == 1 then
    major = tonumber(minor)
  end
  return major, v
end

-- En JDK per major-version, den nyaste vinner.
local function find_jdks()
  local found = {}
  for _, pattern in ipairs(jdk_globs) do
    for _, path in ipairs(vim.fn.glob(pattern, true, true)) do
      local real = vim.uv.fs_realpath(path)
      if real and vim.fn.executable(real .. "/bin/java") == 1 then
        local major, full = read_version(real)
        local newer = not found[major] or select(2, pcall(vim.version.lt, found[major].full, full)) == true
        if major and newer then
          found[major] = { path = real, full = full }
        end
      end
    end
  end
  return found
end

local function runtime_name(major)
  return major == 8 and "JavaSE-1.8" or ("JavaSE-" .. major)
end

local function runtimes(jdks)
  local java_home = vim.env.JAVA_HOME and vim.uv.fs_realpath(vim.env.JAVA_HOME)
  local list, highest = {}, nil
  for major, jdk in pairs(jdks) do
    table.insert(list, { name = runtime_name(major), path = jdk.path, default = jdk.path == java_home })
    highest = math.max(highest or 0, major)
  end
  if not java_home and highest then
    for _, r in ipairs(list) do
      r.default = r.name == runtime_name(highest)
    end
  end
  return list
end

-- jdtls kräver Java 21+ för att köra.
local jdks

function M.java_bin()
  jdks = jdks or find_jdks()
  return M.jdtls_java(jdks)
end

function M.jdtls_java(jdks)
  local best
  for major in pairs(jdks) do
    if major >= 21 and (not best or major > best) then
      best = major
    end
  end
  return best and (jdks[best].path .. "/bin/java") or "java"
end

local function mason(path)
  return vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", path)
end

local function bundles()
  local list =
    vim.fn.glob(mason("java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar"), true, true)
  for _, jar in ipairs(vim.fn.glob(mason("java-test/extension/server/*.jar"), true, true)) do
    local name = vim.fs.basename(jar)
    if name ~= "com.microsoft.java.test.runner-jar-with-dependencies.jar" and name ~= "jacocoagent.jar" then
      table.insert(list, jar)
    end
  end
  vim.list_extend(list, require("spring_boot").java_extensions())
  return list
end

local function config_dir()
  if not is_mac then
    return mason("jdtls/config_linux")
  end
  local arm = mason("jdtls/config_mac_arm")
  if vim.uv.os_uname().machine == "arm64" and vim.uv.fs_stat(arm) then
    return arm
  end
  return mason("jdtls/config_mac")
end

function M.start()
  local launcher = vim.fn.glob(mason("jdtls/plugins/org.eclipse.equinox.launcher_*.jar"), true, true)[1]
  if not launcher then
    vim.notify("jdtls är inte installerad än (:Mason)", vim.log.levels.WARN)
    return
  end

  jdks = jdks or find_jdks()

  local root = vim.fs.root(0, {
    "settings.gradle",
    "settings.gradle.kts",
    "gradlew",
    "mvnw",
    "pom.xml",
    "build.gradle",
    "build.gradle.kts",
    ".git",
  }) or vim.fn.getcwd()
  local workspace =
    vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", vim.fs.basename(root) .. "-" .. vim.fn.sha256(root):sub(1, 8))

  local jdtls = require("jdtls")

  jdtls.start_or_attach({
    cmd = {
      M.jdtls_java(jdks),
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Xmx2g",
      "--add-modules=ALL-SYSTEM",
      "--add-opens",
      "java.base/java.util=ALL-UNNAMED",
      "--add-opens",
      "java.base/java.lang=ALL-UNNAMED",
      "-javaagent:" .. mason("jdtls/lombok.jar"),
      "-jar",
      launcher,
      "-configuration",
      config_dir(),
      "-data",
      workspace,
    },
    root_dir = root,
    init_options = { bundles = bundles() },
    settings = {
      java = {
        configuration = {
          runtimes = runtimes(jdks),
          updateBuildConfiguration = "interactive",
        },
        import = {
          gradle = { enabled = true, wrapper = { enabled = true } },
          maven = { enabled = true },
        },
        format = {
          enabled = true,
          settings = {
            url = vim.uri_from_fname(vim.fn.stdpath("config") .. "/java-style/eclipse-formatter.xml"),
            profile = "m3-java-formatter",
          },
        },
        codeGeneration = {
          hashCodeEquals = { useJava7Objects = true },
          useBlocks = true,
        },
        eclipse = { downloadSources = true },
        maven = { downloadSources = true },
        contentProvider = { preferred = "fernflower" },
        signatureHelp = { enabled = true },
        inlayHints = { parameterNames = { enabled = "literals" } },
        completion = {
          favoriteStaticMembers = {
            "org.junit.jupiter.api.Assertions.*",
            "org.assertj.core.api.Assertions.*",
            "org.mockito.Mockito.*",
            "org.mockito.ArgumentMatchers.*",
          },
        },
        sources = {
          organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 },
        },
      },
    },
  }, { dap = { hotcodereplace = "auto" } })

  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = true, desc = desc })
  end
  map("n", "<leader>jo", jdtls.organize_imports, "Organisera imports")
  map({ "n", "x" }, "<leader>jv", jdtls.extract_variable, "Extrahera variabel")
  map({ "n", "x" }, "<leader>jc", jdtls.extract_constant, "Extrahera konstant")
  map("x", "<leader>jm", function()
    jdtls.extract_method(true)
  end, "Extrahera metod")
  map("n", "<leader>jt", jdtls.test_class, "Testa klassen")
  map("n", "<leader>jn", jdtls.test_nearest_method, "Testa närmaste metod")
end

return M
