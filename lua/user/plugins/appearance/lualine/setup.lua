local palette = require "user.plugins.appearance.lualine.palette"
local components = require "user.plugins.appearance.lualine.components"

local function theme()
  local c = palette.get()
  local base = { bg = c.statusline.bg, fg = c.statusline.fg }
  local right = { bg = c.bg2, fg = c.blue }
  local function section_colors()
    return {
      a = base,
      b = base,
      c = base,
      x = right,
      y = right,
      z = right,
    }
  end

  return {
    normal = section_colors(),
    insert = section_colors(),
    visual = section_colors(),
    replace = section_colors(),
    command = section_colors(),
    terminal = section_colors(),
    inactive = section_colors(),
  }
end

local normal_sections = {
  lualine_a = {
    components.mode,
  },
  lualine_b = {
    components.filetype,
    components.fileformat,
    components.encoding,
    components.diagnostics,
    components.lsp,
    components.fmo,
    components.copilot,
  },
  lualine_c = {},
  lualine_x = {
    components.git_status,
  },
  lualine_y = {
    components.branch,
  },
  lualine_z = {
    components.location,
  },
}

local explorer_sections = {
  lualine_a = {
    components.mode,
  },
  lualine_b = {
    components.cwd,
  },
  lualine_c = {},
  lualine_x = {
    components.git_status_explorer,
  },
  lualine_y = {
    components.branch_global,
  },
  lualine_z = {
    components.location,
  },
}

local extensions = {
  {
    filetypes = { "NvimTree" },
    sections = explorer_sections,
    winbar = {
      lualine_a = { components.explorer_winbar },
    },
    inactive_winbar = {
      lualine_a = { components.explorer_inactive_winbar },
    },
  },
  {
    filetypes = { "DiffviewFiles" },
    winbar = {
      lualine_a = { components.explorer_winbar },
    },
    inactive_winbar = {
      lualine_a = { components.explorer_inactive_winbar },
    },
  },
  {
    filetypes = { "no-neck-pain" },
    winbar = {},
    inactive_winbar = {},
  },
}

require("lualine").setup {
  options = {
    theme = theme,
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    disabled_filetypes = {
      statusline = {},
      winbar = {},
    },
    ignore_focus = {},
    always_divide_middle = false,
    always_show_tabline = false,
    globalstatus = true,
    refresh = {
      statusline = 1000,
      tabline = 1000,
      winbar = 1000,
      refresh_time = 16,
      events = {
        "WinEnter",
        "WinLeave",
        "BufEnter",
        "BufWritePost",
        "BufWinEnter",
        "SessionLoadPost",
        "FileChangedShellPost",
        "VimResized",
        "Filetype",
        "CursorMoved",
        "CursorMovedI",
        "ModeChanged",
        "TabEnter",
        "TabLeave",
        "TabNew",
        "TabClosed",
        "DiagnosticChanged",
        "LspAttach",
        "LspDetach",
      },
    },
  },
  sections = normal_sections,
  inactive_sections = {},
  tabline = {
    lualine_a = {
      components.tabline,
    },
  },
  winbar = {
    lualine_a = {
      components.winbar,
    },
  },
  inactive_winbar = {
    lualine_a = {
      components.inactive_winbar,
    },
  },
  extensions = extensions,
}
