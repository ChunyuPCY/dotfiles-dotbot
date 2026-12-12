local config = (vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config")) .. "/markdownlint/config.jsonc"

return {
  "mfussenegger/nvim-lint",
  optional = true,
  opts = {
    linters = {
      ["markdownlint-cli2"] = {
        -- ~/.markdownlint-cli2.jsonc 不会被 markdownlint-cli2 读取，只能显式传 --config
        args = { "--config", config, "-" },
      },
    },
  },
}
