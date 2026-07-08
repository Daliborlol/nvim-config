-- ~/.config/nvim-fresh/init.lua
--
-- This config runs under NVIM_APPNAME=nvim-fresh (see the `vf` alias in ~/.zshrc).
-- Every stdpath() is namespaced to *-fresh, so the NvChad install at ~/.config/nvim
-- is never read or written. Launch with:  NVIM_APPNAME=nvim-fresh nvim  (alias: vf)

-- Leader FIRST, before lazy loads any plugin, so <leader> maps register correctly.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable netrw early — nvim-tree replaces it.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Pure-editor config (no plugins needed for these).
require "core.options"
require "core.keymaps"
require "core.autocmds"

-- Bootstrap lazy.nvim into ~/.local/share/nvim-fresh/lazy/lazy.nvim
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

-- Auto-import every spec file under lua/plugins/. Adding a plugin = adding one file.
require("lazy").setup {
  spec = { { import = "plugins" } },
  install = { colorscheme = { "catppuccin" } },
  change_detection = { notify = false },
  ui = { border = "rounded" },
  performance = {
    rtp = {
      disabled_plugins = { "netrwPlugin", "tutor", "tohtml", "gzip", "zipPlugin", "tarPlugin" },
    },
  },
}
