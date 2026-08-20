-- lua/plugins/which-key.lua
-- Popup that shows pending <leader> keybindings (v3 API: wk.add).
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = { preset = "modern" }, -- popup delay follows timeoutlen (400ms)
  config = function(_, opts)
    local wk = require "which-key"
    wk.setup(opts)
    -- Group labels for the leader menus. Other modules can call wk.add again.
    wk.add {
      { "<leader>f", group = "find (telescope)" },
      { "<leader>g", group = "git (signs + status)" },
      { "<leader>d", group = "diagnostics / diffview" },
      { "<leader>o", group = "octo (github)" },
      { "<leader>c", group = "code / cargo / git commits" },
      { "<leader>m", group = "marks" },
      { "<leader>y", group = "yank file path" },
    }
  end,
}
