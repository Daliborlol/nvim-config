-- lua/plugins/indent-blankline.lua
-- Indentation guide lines. The setup module is "ibl", not the repo name.
return {
  "lukas-reineke/indent-blankline.nvim",
  main = "ibl",
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    indent = { char = "│" },
    scope = { enabled = true, show_start = false, show_end = false },
  },
}
