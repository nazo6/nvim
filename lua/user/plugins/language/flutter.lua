return {
  "akinsho/flutter-tools.nvim",
  dependencies = { { "nvim-lua/plenary.nvim" } },
  ft = { "dart" },
  enabled = not Args.feature.vscode,
  config = function()
    require("flutter-tools").setup {
      ui = { border = "rounded" },
      widget_guides = { enabled = true },
      closing_tags = { prefix = ">", enabled = true },
      dev_log = { open_cmd = "tabedit" },
      dev_tools = {
        autostart = true,
        autoopen_browser = true,
      },
      lsp = {
        settings = { showTodos = true, completeFunctionCalls = true },
      },
    }

    vim.api.nvim_create_augroup("FlutterOutlineMap", {})
    vim.api.nvim_create_autocmd({ "FileType" }, {
      group = "FlutterOutlineMap",
      once = true,
      pattern = { "dart", "flutterToolsOutline" },
      callback = function()
        map("n", "<leader>o", "<cmd>FlutterOutlineToggle<CR>", { buffer = true })
      end,
    })
  end,
}
