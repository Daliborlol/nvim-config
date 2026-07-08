-- lua/plugins/autopairs.lua
-- Auto-close brackets/quotes. blink.cmp handles the "add ( after completing a
-- function" behaviour natively, so no cmp integration hook is needed here.
return {
  "windwp/nvim-autopairs",
  event = "InsertEnter",
  opts = {},
}
