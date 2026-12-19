return {
  "nvim-lualine/lualine.nvim",
  lazy = false,
  enabled = not Args.feature.vscode,
  dependencies = { "rebelot/kanagawa.nvim", "echasnovski/mini.icons" },
  config = function()
    require "user.plugins.appearance.lualine.setup"
  end,
}
