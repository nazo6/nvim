local M = {}

M.os = vim.uv.os_uname().sysname

M.is_win = M.os == "Windows_NT"
M.is_msys2 = M.is_win and vim.env.MINGW_PREFIX ~= nil

return M
