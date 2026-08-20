-- lua/plugins/lsp.lua
-- Plugin specs for the LSP layer. The actual wiring lives in lua/lsp/init.lua,
-- which nvim-lspconfig's config() requires once everything is loaded.
return {
  -- Mason: installs LSP servers / formatters / linters into ~/.local/share/nvim/mason
  {
    "mason-org/mason.nvim",
    build = ":MasonUpdate",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog" },
    opts = {},
    config = function(_, opts)
      require("mason").setup(opts)
      -- Make mason binaries resolve for LSP/formatters/linters (NvChad did this).
      vim.env.PATH = vim.fn.stdpath "data" .. "/mason/bin:" .. vim.env.PATH
    end,
  },

  -- Declarative "install these tools" list (servers + formatters + linters).
  -- NOT mason-lspconfig: its auto-enable would fight our explicit vim.lsp.enable.
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        -- LSP servers (mason package names)
        "lua-language-server", "html-lsp", "css-lsp", "pyright", "clangd",
        "typescript-language-server", "texlab", "yaml-language-server",
        "intelephense", "json-lsp", "rust-analyzer",
        -- Formatters / linters (closes the "missing on system" gap)
        "stylua", "phpstan",
        -- hls stays via ghcup (not mason); shellcheck is already a system package.
      },
      run_on_start = true,
    },
  },

  -- lazydev: on-demand Neovim runtime library for lua_ls, so editing THIS config
  -- gets full completion for vim.* / vim.uv, etc.
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  -- nvim-lspconfig: kept for its bundled lsp/<name>.lua data files only.
  -- Our lua/lsp/init.lua does the configuring + enabling natively.
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim", -- ensures PATH is set before servers enable
      "saghen/blink.cmp", -- get_lsp_capabilities() for the global config
      "b0o/schemastore.nvim", -- jsonls schemas
    },
    config = function()
      -- Deferred one tick: running this inside the BufReadPre/BufNewFile event
      -- that lazy-loads the plugin suppresses filetypedetect for the very first
      -- buffer when it is a brand-new file (`nvim` then `:e new.lua` -> empty
      -- filetype). Safe: vim.lsp.enable() re-fires FileType for existing
      -- buffers, so nothing misses its LSP attach.
      vim.schedule(function()
        require "lsp"
      end)
    end,
  },
}
