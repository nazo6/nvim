return {
  "mrjones2014/smart-splits.nvim",
  enabled = not Args.feature.vscode,
  init = function()
    map("n", "<A-h>", "<cmd>lua require('smart-splits').resize_left()<CR>")
    map("n", "<A-j>", "<cmd>lua require('smart-splits').resize_down()<CR>")
    map("n", "<A-k>", "<cmd>lua require('smart-splits').resize_up()<CR>")
    map("n", "<A-l>", "<cmd>lua require('smart-splits').resize_right()<CR>")
    -- moving between splits
    map("n", "<C-h>", "<cmd>lua require('smart-splits').move_cursor_left()<CR>")
    map("n", "<C-j>", "<cmd>lua require('smart-splits').move_cursor_down()<CR>")
    map("n", "<C-k>", "<cmd>lua require('smart-splits').move_cursor_up()<CR>")
    map("n", "<C-l>", "<cmd>lua require('smart-splits').move_cursor_right()<CR>")
  end,
  config = function()
    require("smart-splits").setup {
      ignored_filetypes = {
        "nofile",
        "quickfix",
        "prompt",
      },
      ignored_buftypes = { "neo-tree", "NvimTree" },
    }
  end,
}
