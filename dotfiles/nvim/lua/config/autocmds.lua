-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- These files are aligned by hand: no format on save (<leader>cf still formats)
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "nix", "sh" },
  callback = function()
    vim.b.autoformat = false
  end,
})
