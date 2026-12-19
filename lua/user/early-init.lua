vim.g.mapleader = " "
vim.g.maplocalleader = ","

if not vim.g.vscode then
  require("vim._core.ui2").enable {}
end

if vim.fn.has "win32" == 1 then
  -- HACK: For some reason, the default `vim.ui.open` function does not work correctly on my environment.
  -- Prepending `cmd /c` to default cmd for `vim.ui.open` makes it work.
  local open = vim.ui.open
  vim.ui.open = function(path, opts)
    opts = opts or {}
    opts.cmd = opts.cmd or { "cmd", "/c", "rundll32", "url.dll,FileProtocolHandler" }
    return open(path, opts)
  end
end

-- Global helper used throughout this config
map = vim.keymap.set
