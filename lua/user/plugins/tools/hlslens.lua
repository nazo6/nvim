return {
  "kevinhwang91/nvim-hlslens",
  event = { "BufRead" },
  enabled = not Args.feature.vscode,
  init = function()
    local kopts = { silent = true }
    map("n", "n", [[<Cmd>execute('normal! ' . v:count1 . 'n')<CR><Cmd>lua require('hlslens').start()<CR>]], kopts)
    map("n", "N", [[<Cmd>execute('normal! ' . v:count1 . 'N')<CR><Cmd>lua require('hlslens').start()<CR>]], kopts)
    map("n", "*", [[*<Cmd>lua require('hlslens').start()<CR>]], kopts)
    map("n", "#", [[#<Cmd>lua require('hlslens').start()<CR>]], kopts)
    map("n", "g*", [[g*<Cmd>lua require('hlslens').start()<CR>]], kopts)
    map("n", "g#", [[g#<Cmd>lua require('hlslens').start()<CR>]], kopts)
  end,
  config = function()
    require("hlslens").setup {
      calm_down = true,
      nearest_only = true,
      nearest_float_when = "always",
    }
  end,
}
