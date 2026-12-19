local M = {}

local function hex_to_rgb(hex)
  hex = hex:gsub("#", "")
  if #hex == 3 then
    hex = hex:gsub("(.)", "%1%1")
  end
  return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

local function rgb_to_hex(r, g, b)
  return string.format("#%02x%02x%02x", r, g, b)
end

local function generate_shades(start_hex, end_hex, n)
  local sr, sg, sb = hex_to_rgb(start_hex)
  local er, eg, eb = hex_to_rgb(end_hex)
  local shades = {}
  for i = 0, n - 1 do
    local t = i / (n - 1)
    shades[i + 1] = rgb_to_hex(
      math.floor(sr + t * (er - sr)),
      math.floor(sg + t * (eg - sg)),
      math.floor(sb + t * (eb - sb))
    )
  end
  return shades
end

local function resolve_hl(name)
  local seen = {}
  local hl = vim.api.nvim_get_hl(0, { name = name })
  while hl and hl.link and not seen[hl.link] do
    seen[hl.link] = true
    hl = vim.api.nvim_get_hl(0, { name = hl.link })
  end
  local result = {}
  if hl then
    if hl.fg then
      result.fg = string.format("#%06x", hl.fg)
    end
    if hl.bg then
      result.bg = string.format("#%06x", hl.bg)
    end
    if hl.bold then
      result.bold = true
    end
    if hl.italic then
      result.italic = true
    end
  end
  return result
end

local hl_cache = {}
local hl_count = 0

---Returns a statusline highlight group escape for the given color definition.
---@param hl? { fg?: string, bg?: string, bold?: boolean, italic?: boolean }
---@return string
function M.hl(hl)
  hl = hl or {}
  local key = table.concat({
    tostring(hl.fg),
    tostring(hl.bg),
    tostring(hl.bold),
    tostring(hl.italic),
  }, "|")

  local name = hl_cache[key]
  if not name then
    hl_count = hl_count + 1
    name = "LualineNougat" .. hl_count
    local def = {}
    if hl.fg ~= nil then
      def.fg = hl.fg
    end
    if hl.bg ~= nil then
      def.bg = hl.bg
    end
    if hl.bold ~= nil then
      def.bold = hl.bold
    end
    if hl.italic ~= nil then
      def.italic = hl.italic
    end
    vim.api.nvim_set_hl(0, name, def)
    hl_cache[key] = name
  end

  return "%#" .. name .. "#"
end

---Escapes literal percent signs for use in statusline strings.
---@param str any
---@return string
function M.esc(str)
  return (tostring(str):gsub("%%", "%%%%"))
end

local filetype_override = {
  fugitive = "git",
  gitcommit = "git",
}

---@param ft? string
---@return string?, string?
function M.icon_by_filetype(ft)
  local ok, devicons = pcall(require, "nvim-web-devicons")
  if not ok then
    return nil, nil
  end
  return devicons.get_icon_color_by_filetype(filetype_override[ft or ""] or ft or "", { default = true })
end

local cached_colors, cached_key
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("user.lualine.palette", { clear = true }),
  callback = function()
    cached_colors, cached_key = nil, nil
  end,
})

---@return table
function M.get()
  local key = tostring(vim.g.colors_name) .. ":" .. tostring(vim.o.background)
  if cached_colors and cached_key == key then
    return cached_colors
  end

  local normal = resolve_hl("Normal")
  local bg = normal.bg or vim.g.terminal_color_0 or "#000000"
  local fg = normal.fg or vim.g.terminal_color_15 or "#ffffff"
  local shades = generate_shades(bg, fg, 10)

  local c = {
    bg = bg,
    fg = fg,
    bg0 = shades[1],
    bg1 = shades[2],
    bg2 = shades[3],
    bg3 = shades[4],
    bg4 = shades[5],
    fg4 = shades[6],
    fg3 = shades[7],
    fg2 = shades[8],
    fg1 = shades[9],
    fg0 = shades[10],
    red = vim.g.terminal_color_9 or "red",
    green = vim.g.terminal_color_10 or "green",
    yellow = vim.g.terminal_color_11 or "yellow",
    blue = vim.g.terminal_color_12 or "blue",
    magenta = vim.g.terminal_color_13 or "magenta",
    cyan = vim.g.terminal_color_14 or "cyan",
    statusline = resolve_hl("StatusLine"),
    statusline_nc = resolve_hl("StatusLineNC"),
    tabline_fill = resolve_hl("TabLineFill"),
    diag = {},
    winbar = require("user.config.colors").get().winbar,
  }

  c.diag.error = resolve_hl("DiagnosticError").fg or c.red
  c.diag.warn = resolve_hl("DiagnosticWarn").fg or c.yellow
  c.diag.info = resolve_hl("DiagnosticInfo").fg or c.blue
  c.diag.hint = resolve_hl("DiagnosticHint").fg or c.cyan

  cached_colors, cached_key = c, key

  return c
end

return M
