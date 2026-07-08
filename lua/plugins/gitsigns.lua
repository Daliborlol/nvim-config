-- lua/plugins/gitsigns.lua
-- Git gutter signs + hunk actions (replaces NvChad's gitsigns wiring).
return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    on_attach = function(bufnr)
      local gs = require "gitsigns"
      local function map(l, r, desc)
        vim.keymap.set("n", l, r, { buffer = bufnr, desc = desc })
      end
      -- Hunk navigation (NvChad ]c / [c)
      map("]c", function()
        gs.nav_hunk "next"
      end, "Next hunk")
      map("[c", function()
        gs.nav_hunk "prev"
      end, "Prev hunk")
      -- Actions (avoid <leader>gt / <leader>cm — those are telescope git pickers)
      map("<leader>gb", function()
        gs.blame_line { full = true }
      end, "Blame line")
      map("<leader>gp", gs.preview_hunk, "Preview hunk")
      map("<leader>gs", gs.stage_hunk, "Stage hunk")
      map("<leader>gr", gs.reset_hunk, "Reset hunk")
      map("<leader>gR", gs.reset_buffer, "Reset buffer")
      map("<leader>gd", gs.diffthis, "Diff this")
    end,
  },
}
