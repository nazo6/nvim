local palette = require "user.plugins.appearance.lualine.palette"

local M = {}

local fmo_cache = {}
vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach", "FileType", "BufWipeout" }, {
  group = vim.api.nvim_create_augroup("user.lualine.fmo", { clear = true }),
  callback = function(args)
    if args.buf and args.buf > 0 then
      fmo_cache[args.buf] = nil
    else
      fmo_cache = {}
    end
  end,
})

local no_sep = { left = "", right = "" }

local function component(fn, opts)
  opts = opts or {}
  opts[1] = fn
  opts.padding = opts.padding or 0
  if opts.separator == nil then
    opts.separator = no_sep
  end
  return opts
end

local mode_group = {
  ["n"] = "normal",
  ["no"] = "normal",
  ["nov"] = "normal",
  ["noV"] = "normal",
  ["no\22"] = "normal",
  ["niI"] = "normal",
  ["niR"] = "normal",
  ["niV"] = "normal",
  ["nt"] = "normal",
  ["ntT"] = "normal",

  ["v"] = "visual",
  ["vs"] = "visual",
  ["V"] = "visual",
  ["Vs"] = "visual",
  ["\22"] = "visual",
  ["\22s"] = "visual",

  ["s"] = "visual",
  ["S"] = "visual",
  ["\19"] = "visual",

  ["i"] = "insert",
  ["ic"] = "insert",
  ["ix"] = "insert",

  ["R"] = "replace",
  ["Rc"] = "replace",
  ["Rx"] = "replace",
  ["Rv"] = "replace",
  ["Rvc"] = "replace",
  ["Rvx"] = "replace",

  ["c"] = "commandline",
  ["cv"] = "commandline",
  ["ce"] = "commandline",
  ["r"] = "commandline",
  ["rm"] = "commandline",
  ["r?"] = "commandline",
  ["!"] = "commandline",

  ["t"] = "terminal",
  ["-"] = "inactive",
}

M.mode = component(function(_, is_focused)
  local c = palette.get()
  local group = mode_group[vim.fn.mode(1)] or "normal"

  local bg, fg
  if not is_focused then
    bg = c.statusline_nc.fg or c.statusline.fg
    fg = c.statusline_nc.bg or c.statusline.bg
  else
    local colors = {
      normal = { c.statusline.fg, c.statusline.bg },
      visual = { c.yellow, c.statusline.bg },
      insert = { c.blue, c.statusline.bg },
      replace = { c.magenta, c.statusline.bg },
      commandline = { c.green, c.statusline.bg },
      terminal = { c.cyan, c.statusline.bg },
      inactive = { c.statusline.fg, c.statusline.bg },
    }
    local pair = colors[group] or colors.normal
    bg, fg = pair[1], pair[2]
  end

  return palette.hl { bg = bg, fg = fg } .. " "
end)

M.filetype = component(function()
  local c = palette.get()
  local ft = vim.bo.filetype
  if ft == nil or ft == "" then
    ft = "-"
  end
  return palette.hl { bg = c.bg2, fg = "white" } .. " " .. palette.esc(ft) .. " "
end)

M.fileformat = component(function()
  local c = palette.get()
  local ff = vim.bo.fileformat
  local text = ff == "unix" and "LF" or ff == "mac" and "CR" or "CRLF"
  return palette.hl { bg = c.bg2, fg = c.bg4 }
    .. "┃"
    .. palette.hl { bg = c.bg2, fg = "white" }
    .. " "
    .. text
    .. " "
end)

M.encoding = component(function()
  local c = palette.get()
  local enc = (vim.bo.fileencoding ~= "" and vim.bo.fileencoding) or vim.o.encoding
  enc = enc:upper()
  return palette.hl { bg = c.bg2, fg = c.bg4 }
    .. "┃"
    .. palette.hl { bg = c.bg2, fg = "white" }
    .. " "
    .. palette.esc(enc)
    .. " "
end, { separator = { right = "" } })

M.diagnostics = component(function()
  local c = palette.get()
  local count = vim.diagnostic.count(0) or {}
  local sev = vim.diagnostic.severity
  local items = {}

  local function add(severity, symbol, fg)
    local n = count[severity] or 0
    if n > 0 then
      items[#items + 1] = palette.hl { bg = c.bg, fg = fg } .. symbol .. n
    end
  end

  add(sev.ERROR, " ", c.diag.error)
  add(sev.WARN, " ", c.diag.warn)
  add(sev.INFO, " ", c.diag.info)
  add(sev.HINT, "󰌶 ", c.diag.hint)

  if #items == 0 then
    return ""
  end

  local item_hl = palette.hl { bg = c.bg, fg = c.statusline.fg }
  return item_hl .. " " .. table.concat(items, " ") .. " "
end)

M.lsp = component(function()
  local c = palette.get()
  local get_clients = vim.lsp.get_clients or vim.lsp.get_active_clients
  local clients = get_clients { bufnr = vim.api.nvim_get_current_buf() }
  local names = {}
  for _, client in ipairs(clients) do
    if client.name ~= "copilot" then
      names[#names + 1] = palette.esc(client.name)
    end
  end
  if #names == 0 then
    return ""
  end
  return palette.hl { bg = c.statusline.bg, fg = c.fg } .. "  " .. table.concat(names, " ")
end)

M.fmo = component(function()
  local c = palette.get()
  if package.loaded["fmo"] == nil then
    return ""
  end
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.bo[bufnr].filetype == "" then
    return ""
  end
  local formatters = fmo_cache[bufnr]
  if formatters == nil then
    local ok, result = pcall(function()
      return require("fmo").get_formatters(0)
    end)
    formatters = ok and result or false
    fmo_cache[bufnr] = formatters
  end
  if not formatters or #formatters == 0 then
    return ""
  end
  local parts = {}
  for _, formatter in ipairs(formatters) do
    parts[#parts + 1] = formatter.type .. ":" .. formatter.name .. " "
  end
  return palette.hl { bg = c.statusline.bg, fg = c.fg } .. "  " .. table.concat(parts)
end)

M.copilot = component(function()
  local c = palette.get()
  if package.loaded["copilot"] == nil then
    return ""
  end
  local ok, status = pcall(function()
    return require("copilot.status").data.status
  end)
  if not ok then
    return ""
  end
  local content
  if status == "Normal" then
    content = ""
  elseif status == "InProgress" then
    content = "  "
  elseif status == "Warning" then
    content = "  "
  end
  if content == nil then
    return ""
  end
  return palette.hl { bg = c.statusline.bg, fg = c.fg } .. "  " .. content
end)

local function make_git_status(left_sep)
  return component(function()
    local c = palette.get()
    local git = vim.b.gitsigns_status_dict or {}
    local added = git.added or 0
    local changed = git.changed or 0
    local removed = git.removed or 0
    if added == 0 and changed == 0 and removed == 0 then
      return ""
    end

    local base = palette.hl { bg = c.bg2, fg = c.statusline.fg }
    local parts = { base }
    if added > 0 then
      parts[#parts + 1] = palette.hl { bg = c.bg2, fg = c.green } .. " +" .. added
    end
    if changed > 0 then
      parts[#parts + 1] = palette.hl { bg = c.bg2, fg = c.blue } .. " ~" .. changed
    end
    if removed > 0 then
      parts[#parts + 1] = palette.hl { bg = c.bg2, fg = c.red } .. " -" .. removed
    end
    parts[#parts + 1] = base .. " "
    return table.concat(parts)
  end, { separator = left_sep and { left = left_sep } or no_sep })
end

M.git_status = make_git_status ""
M.git_status_explorer = make_git_status(false)

local function make_branch(global)
  return component(function()
    local c = palette.get()
    local branch = (global and vim.g.gitsigns_head or vim.b.gitsigns_head) or ""
    if branch == "" then
      return ""
    end
    return palette.hl { bg = c.green, fg = c.bg2 } .. "  " .. palette.esc(branch) .. " "
  end, { separator = { left = "" } })
end

M.branch = make_branch(false)
M.branch_global = make_branch(true)

M.location = component(function()
  return string.format("%2d:%2d", vim.fn.line ".", vim.fn.col ".")
end, {
  padding = 1,
  separator = { left = "" },
  color = function()
    local c = palette.get()
    return { bg = c.bg2, fg = c.blue }
  end,
})

M.cwd = component(function()
  local c = palette.get()
  return palette.hl { bg = c.bg2, fg = "white" } .. " " .. palette.esc(vim.fn.getcwd(0, 0)) .. " "
end, { separator = { right = "" } })

local function winbar(focused)
  return function()
    local c = palette.get()
    local wb = c.winbar
    local title = focused and wb.active.title or wb.inactive.title
    local other = focused and wb.active.other or wb.inactive.other

    local title_hl = palette.hl { fg = title.fg, bg = title.bg }
    local other_hl = palette.hl { fg = other.fg, bg = other.bg }
    local parts = {}

    local icon, icon_color = palette.icon_by_filetype(vim.bo.filetype)
    if icon then
      parts[#parts + 1] = palette.hl { fg = icon_color, bg = title.bg } .. " " .. icon
    end

    local filename = vim.fn.expand "%:."
    if filename == nil or filename == "" then
      filename = "[No Name]"
    end
    parts[#parts + 1] = title_hl .. " " .. palette.esc(filename) .. " "

    local status_parts = {}
    if vim.bo.readonly then
      status_parts[#status_parts + 1] = ""
    end
    if vim.bo.modified then
      status_parts[#status_parts + 1] = focused and "●" or "󰏫"
    end
    if not vim.bo.modifiable then
      status_parts[#status_parts + 1] = "󰏯"
    end
    if #status_parts > 0 then
      parts[#parts + 1] = title_hl .. table.concat(status_parts, " ") .. " "
    end

    parts[#parts + 1] = palette.hl { fg = title.bg, bg = other.bg } .. ""

    if focused and package.loaded["nvim-navic"] then
      local ok, navic = pcall(require, "nvim-navic")
      if ok and navic.is_available() then
        local location = navic.get_location()
        if location ~= nil and location ~= "" then
          parts[#parts + 1] = other_hl .. " " .. location .. " "
        end
      end
    end

    parts[#parts + 1] = other_hl
    return table.concat(parts)
  end
end

M.winbar = component(winbar(true))
M.inactive_winbar = component(winbar(false))

local function explorer_winbar(focused)
  return function()
    local c = palette.get()
    if focused then
      return palette.hl { fg = c.blue, bg = c.bg2 }
        .. "       "
        .. palette.hl { fg = c.bg2 }
        .. ""
        .. palette.hl {}
    end
    return palette.hl { fg = c.blue } .. "       " .. palette.hl {}
  end
end

M.explorer_winbar = component(explorer_winbar(true))
M.explorer_inactive_winbar = component(explorer_winbar(false))

M.tabline = component(function()
  local c = palette.get()
  local active_hl = { bg = c.bg, fg = c.blue }
  local inactive_hl = { bg = c.bg2, fg = c.fg2 }
  local current_tabpage = vim.api.nvim_get_current_tabpage()
  local parts = {}

  for _, tabid in ipairs(vim.api.nvim_list_tabpages()) do
    local tabnr = vim.api.nvim_tabpage_get_number(tabid)
    local is_current = tabid == current_tabpage
    local winid = vim.api.nvim_tabpage_get_win(tabid)
    local bufnr = vim.api.nvim_win_get_buf(winid)
    local hl = is_current and active_hl or inactive_hl
    local hl_str = palette.hl(hl)

    local tab = { hl_str, " " }
    local icon, icon_color = palette.icon_by_filetype(vim.bo[bufnr].filetype)
    if icon then
      tab[#tab + 1] = palette.hl { fg = icon_color or hl.fg, bg = hl.bg }
      tab[#tab + 1] = icon
    end
    tab[#tab + 1] = hl_str
    tab[#tab + 1] = " "
    tab[#tab + 1] = "%" .. tabnr .. "T"
    tab[#tab + 1] = palette.esc(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t"))
    tab[#tab + 1] = "%T"
    if vim.bo[bufnr].modified then
      tab[#tab + 1] = " ●"
    end
    tab[#tab + 1] = " %" .. tabnr .. "X󰅖%X "
    parts[#parts + 1] = table.concat(tab)
  end

  local fill = c.tabline_fill
  parts[#parts + 1] = palette.hl { fg = fill.fg, bg = fill.bg }
  return table.concat(parts)
end)

return M
