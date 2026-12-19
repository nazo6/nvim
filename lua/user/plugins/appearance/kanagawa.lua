return {
  "rebelot/kanagawa.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    local kanagawa = require "kanagawa"
    kanagawa.setup {
      commentStyle = { italic = true },
      keywordStyle = { italic = true },
      statementStyle = { bold = true },
      variablebuiltinStyle = { italic = true },
      undercurl = true,
      specialReturn = true,
      specialException = true,
      transparent = false,
      theme = "wave",
      compile = true,
      overrides = function(colors)
        local theme = colors.theme
        local palette = colors.palette
        return {
          Visual = { bg = "#2b4960" },
          Folded = { bg = "#342e4f" },
          CursorLineNr = { fg = theme.diag.warning, bg = theme.ui.bg_p2, bold = true },

          DiagnosticVirtualTextError = { link = "DiagnosticError" },
          DiagnosticVirtualTextWarn = { link = "DiagnosticWarn" },
          DiagnosticVirtualTextInfo = { link = "DiagnosticInfo" },
          DiagnosticVirtualTextHint = { link = "DiagnosticHint" },

          DiagnosticSignInfo = { fg = palette.dragonBlue },
          DiagnosticSignWarn = { fg = palette.roninYellow },

          GitSignsAdd = { fg = theme.vcs.added },
          GitSignsChange = { fg = theme.vcs.changed },
          GitSignsDelete = { fg = theme.vcs.removed },

          NvimTreeWindowPicker = { bg = palette.autumnRed },

          PackageInfoOutdatedVersion = { link = "DiagnosticWarn" },
          PackageInfoUpToDateVersion = { link = "DiagnosticInfo" },
        }
      end,
    }

    local palette = require("kanagawa.colors").setup { theme = "wave" }.palette
    require("user.config.colors").set {
      winbar = {
        active = {
          title = { fg = "white", bg = palette.waveRed },
          other = { fg = palette.fujiWhite, bg = palette.winterRed },
        },
        inactive = {
          title = { bg = palette.sumiInk0 },
          other = { bg = palette.sumiInk4 },
        },
      },
    }

    vim.api.nvim_create_autocmd({ "BufWritePost" }, {
      pattern = "*/nvim/lua/user/plugins/appearance/kanagawa.lua",
      group = vim.api.nvim_create_augroup("kanagawa_compile", { clear = true }),
      callback = function()
        vim.cmd "KanagawaCompile"
      end,
    })

    vim.cmd "colorscheme kanagawa"
  end,
}
