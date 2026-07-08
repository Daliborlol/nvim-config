-- lua/plugins/nvim-tree.lua
-- File explorer. netrw is disabled in init.lua (nvim-tree requires that).
return {
  "nvim-tree/nvim-tree.lua",
  cmd = { "NvimTreeToggle", "NvimTreeFocus" },
  keys = {
    { "<C-n>", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file tree" },
    { "<leader>e", "<cmd>NvimTreeFocus<cr>", desc = "Focus file tree" },
  },
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    filters = { dotfiles = false },
    git = { enable = true },
    view = { width = 30, side = "left" },
    renderer = { group_empty = true },
  },
}
