-- lua/plugins/diffview.lua
-- Git diff / file-history review UI. No treesitter workaround needed: installed
-- parsers + catppuccin's bg-only Diff* groups keep changed code coloured.
return {
  "sindrets/diffview.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  cmd = {
    "DiffviewOpen",
    "DiffviewClose",
    "DiffviewFileHistory",
    "DiffviewToggleFiles",
    "DiffviewFocusFiles",
    "DiffviewRefresh",
  },
  keys = {
    { "<leader>dv", "<cmd>DiffviewOpen<cr>", desc = "Diffview: open" },
    { "<leader>dh", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview: file history" },
    { "<leader>dH", "<cmd>DiffviewFileHistory<cr>", desc = "Diffview: branch history" },
    { "<leader>dq", "<cmd>DiffviewClose<cr>", desc = "Diffview: close" },
  },
  opts = {
    -- Blend the diff background with syntax fg so changed code reads clearly.
    -- Not required to avoid monochrome (catppuccin Diff* are bg-only) — a nicety.
    enhanced_diff_hl = true,
  },
}
