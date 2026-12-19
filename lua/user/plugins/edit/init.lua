return {
  {
    "folke/todo-comments.nvim",
    dependencies = { { "nvim-lua/plenary.nvim" } },
    event = { "BufRead" },
    config = function()
      require("todo-comments").setup {}
    end,
  },
  { "nvim-mini/mini.comment", version = "*", event = { "BufRead" } },
  {
    "danymat/neogen",
    config = true,
    cmd = "Neogen",
  },
}
