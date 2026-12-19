return {
  "folke/snacks.nvim",
  event = "BufReadPre",
  keys = {
    {
      "<C-g><C-g>",
      mode = { "n" },
      function()
        Snacks.lazygit.open()
      end,
    },
    {
      "<C-\\>",
      mode = { "n", "t" },
      function()
        Snacks.terminal.toggle(nil, { auto_close = false })
      end,
      desc = "[terminal] toggle",
    },
    {
      "<leader>n",
      mode = { "n" },
      function()
        Snacks.zen()
      end,
      desc = "[zen] toggle",
    },
  },
  opts = function()
    -- Toggle the profiler
    Snacks.toggle.profiler():map "<leader>spp"
    -- Toggle the profiler highlights
    Snacks.toggle.profiler_highlights():map "<leader>sph"

    ---@type snacks.Config
    return {
      terminal = {
        enabled = true,
        auto_close = false,
        win = {
          keys = {
            term_normal = {
              "<Esc>",
              function()
                vim.cmd "stopinsert"
              end,
              mode = "t",
              desc = "Exit terminal mode",
            },
          },
        },
      },
      zen = {
        enabled = true,
      },
      indent = {
        enable = true,
        animate = {
          duration = {
            total = 200,
          },
        },
      },
      bigfile = {
        setup = function(ctx)
          vim.cmd [[NoMatchParen]]
          -- require("illuminate").pause_buf()
          Snacks.util.wo(0, { foldmethod = "manual", statuscolumn = "", conceallevel = 0 })
          vim.schedule(function()
            vim.bo[ctx.buf].syntax = ctx.ft
          end)
        end,
      },
    }
  end,
}
