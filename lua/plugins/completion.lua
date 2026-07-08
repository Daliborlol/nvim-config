-- lua/plugins/completion.lua
-- blink.cmp — a single plugin replacing the old nvim-cmp + cmp-nvim-lsp/buffer/
-- lua/path + cmp_luasnip stack. Fast, batteries-included, and it exposes
-- get_lsp_capabilities() so the native vim.lsp.config('*') gets completion
-- capabilities without any framework (see lua/lsp/init.lua).
--
-- Supermaven (inline AI ghost text) is separate and coexists. The ONLY key clash
-- is <C-k>: blink's default binds it to signature help, supermaven binds it to
-- accept-suggestion. We free <C-k> below (signature help is shown automatically
-- instead), so supermaven keeps <C-k>. Supermaven's <C-j>/<C-]> have no blink
-- default, so no other conflict.
return {
  "saghen/blink.cmp",
  version = "1.*", -- pulls the prebuilt fuzzy-matcher binary
  dependencies = {
    { "L3MON4D3/LuaSnip", version = "2.*" },
    "rafamadriz/friendly-snippets",
  },
  event = "InsertEnter",
  opts = {
    snippets = { preset = "luasnip" },
    keymap = {
      preset = "default", -- <C-y> accept, <C-n>/<C-p> select, <C-e> hide
      ["<C-k>"] = false, -- free <C-k> for supermaven
    },
    appearance = { nerd_font_variant = "mono" },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
    signature = { enabled = true }, -- auto signature help (was on <C-k>)
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 250 },
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
  opts_extend = { "sources.default" },
}
