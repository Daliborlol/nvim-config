-- lua/plugins/telescope.lua
-- Fuzzy finder. Keymaps mirror the NvChad scheme so muscle memory carries over.
return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    -- Optional native sorter; needs make + a C compiler. pcall-loaded below, so
    -- if it fails to build telescope just falls back to its Lua sorter.
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  keys = {
    { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
    { "<leader>fa", "<cmd>Telescope find_files hidden=true no_ignore=true follow=true<cr>", desc = "Find all (hidden/ignored)" },
    { "<leader>fw", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
    { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
    { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
    { "<leader>fo", "<cmd>Telescope oldfiles<cr>", desc = "Old files" },
    { "<leader>fz", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Fuzzy in buffer" },
    { "<leader>ma", "<cmd>Telescope marks<cr>", desc = "Marks" },
    { "<leader>gt", "<cmd>Telescope git_status<cr>", desc = "Git status" },
    { "<leader>cm", "<cmd>Telescope git_commits<cr>", desc = "Git commits" },
  },
  opts = {
    defaults = {
      mappings = { i = { ["<C-h>"] = "which_key" } },
    },
    pickers = {
      find_files = {
        -- fd is not installed by default, so drive find_files with ripgrep.
        -- (Install fd with `sudo pacman -S fd` and you can delete this override.)
        find_command = { "rg", "--files", "--hidden", "--glob", "!**/.git/*" },
      },
    },
  },
  config = function(_, opts)
    local t = require "telescope"
    t.setup(opts)
    pcall(t.load_extension, "fzf") -- no-op if fzf-native didn't build
  end,
}
