-- lua/plugins/lualine.lua
-- Statusline (replaces NvChad's base46-driven statusline). One global bar to match
-- laststatus=3.
return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    options = {
      -- catppuccin ships its lualine theme as "catppuccin-nvim" (a generic theme
      -- that tracks whatever flavour you set), NOT plain "catppuccin" — using
      -- "catppuccin" triggers lualine's "Theme not found, falling back to auto".
      theme = "catppuccin-nvim",
      globalstatus = true,
      component_separators = "",
      section_separators = "",
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch", "diff" },
      lualine_c = { { "filename", path = 1 } }, -- 1 = relative path
      lualine_x = { "diagnostics", "filetype" },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },
  },
}
