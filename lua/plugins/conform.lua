-- lua/plugins/conform.lua
-- Formatting. Format-on-save is ON (your choice), but ONLY runs the formatters
-- configured below — i.e. lua via stylua. It does NOT fall back to LSP formatting,
-- so saving a .php file will NOT get silently reformatted (EspoCRM has its own
-- style; auto-reformat would create noisy diffs).
--
-- To add PHP formatting later, add e.g. `php = { "pint" }` or `{ "php_cs_fixer" }`
-- to formatters_by_ft. To also format filetypes with no conform formatter via the
-- LSP, add `lsp_format = "fallback"` to format_on_save.
--
-- stylua is installed via mason (see lua/plugins/lsp.lua). It auto-discovers the
-- .stylua.toml at the config root (col 120, 2-space, double quotes).
return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>fm",
      function()
        require("conform").format { lsp_format = "fallback" }
      end,
      mode = { "n", "v" },
      desc = "Format buffer",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
    },
    format_on_save = { timeout_ms = 500 },
  },
}
