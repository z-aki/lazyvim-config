-- Returns the newest sdkman JDK directory for a major version (e.g. 25, 21, 8).
local function sdkman_jdk(major)
  local best_dir, best_ver
  for _, dir in ipairs(vim.fn.glob(vim.fn.expand("~/.sdkman/candidates/java/") .. major .. ".*", false, true)) do
    local ver = vim.version.parse(vim.fn.fnamemodify(dir, ":t"), { strict = false })
    if not best_ver or ver > best_ver then
      best_dir, best_ver = dir, ver
    end
  end
  return best_dir
end

return {
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      -- Add custom JVM args to the cmd
      local jvm_args = {
        "-Xms2g",
        "-Xmx40g",
        "-XX:+UseParallelGC",
        "-XX:GCTimeRatio=4",
        "-XX:AdaptiveSizePolicyWeight=90",
        "-Dsun.zip.disableMemoryMapping=true",
        "-Xlog:disable",
      }

      for _, arg in ipairs(jvm_args) do
        table.insert(opts.cmd, string.format("--jvm-arg=%s", arg))
      end

      -- The jdtls server itself requires Java 25+, independent of the project's JDK.
      table.insert(opts.cmd, "--java-executable=" .. sdkman_jdk(25) .. "/bin/java")

      -- Add custom settings
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          maxConcurrentBuilds = 8,
          configuration = {
            runtimes = {
              { name = "JavaSE-17", path = sdkman_jdk(17) },
              { name = "JavaSE-21", path = sdkman_jdk(21), default = true },
              { name = "JavaSE-1.8", path = sdkman_jdk(8) },
            },
          },
          completion = {
            maxResults = 10,
          },
        },
      })

      return opts
    end,
  },
  {
    "mfussenegger/nvim-dap",
    config = function() end,
  },
}
