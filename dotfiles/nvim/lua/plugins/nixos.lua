-- Mason downloads prebuilt binaries, which don't run on NixOS. Language servers and
-- formatters come from environment.systemPackages in configuration.nix instead.
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },

  {
    "neovim/nvim-lspconfig",
    opts = { servers = { nil_ls = {} } }, -- Nix; lua_ls is already in LazyVim
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "nix" } },
  },
}
