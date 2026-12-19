local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "--single-branch",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  }
end
vim.opt.runtimepath:prepend(lazypath)

local spec = {
  { import = "user.plugins.appearance" },
  { import = "user.plugins.common" },
  { import = "user.plugins.debug" },
  { import = "user.plugins.edit" },
  { import = "user.plugins.external" },
  { import = "user.plugins.git" },
  { import = "user.plugins.language" },
  { import = "user.plugins.lsp" },
  { import = "user.plugins.tools" },
  { import = "user.plugins.treesitter" },
}

if Args.feature.ai.enabled then
  table.insert(spec, { import = "user.plugins.ai" })
end

local available, local_spec = pcall(require, "user.local.plugins")
if available then
  table.insert(spec, local_spec)
end

require("lazy").setup(spec, {
  defaults = {
    lazy = true,
  },
  change_detection = {
    enabled = false,
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "matchit",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "zipPlugin",
        "man",
      },
    },
  },
})

-- vimdoc-ja tracks generated doc/tags-ja in git, while lazy.nvim runs :helptags
-- after updates. The regenerated file differs from the committed one and blocks
-- future updates as a local change, so reset it before update operations.
vim.api.nvim_create_autocmd("User", {
  pattern = { "LazyUpdatePre", "LazySyncPre", "LazyRestorePre", "LazyCheckPre" },
  group = vim.api.nvim_create_augroup("lazy_vimdoc_ja_tags", { clear = true }),
  callback = function()
    local dir = vim.fn.stdpath "data" .. "/lazy/vimdoc-ja"
    if vim.fn.isdirectory(dir) ~= 1 then
      return
    end
    local output = vim.fn.system { "git", "-C", dir, "checkout", "--", "doc/tags-ja" }
    if vim.v.shell_error ~= 0 then
      vim.notify("Failed to reset vimdoc-ja doc/tags-ja: " .. output, vim.log.levels.WARN)
    end
  end,
})

map("n", "<leader>l", "<cmd>Lazy<CR>")
