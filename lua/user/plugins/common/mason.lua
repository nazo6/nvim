return {
  "mason-org/mason.nvim",
  cmd = { "Mason", "MasonInstall" },
  event = { "BufRead", "InsertEnter" },
  config = function()
    require("mason").setup {
      registries = {
        "github:mason-org/mason-registry",
      },
    }
  end,
}
