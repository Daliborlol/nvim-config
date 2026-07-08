-- lua/plugins/bufferline.lua
-- Buffer tabs (replaces NvChad's tabufline). Your <Tab>/<S-Tab> maps (core/keymaps)
-- do bnext/bprevious and the tabs follow.
return {
  "akinsho/bufferline.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    options = {
      mode = "buffers",
      diagnostics = "nvim_lsp",
      always_show_bufferline = true,
      offsets = {
        { filetype = "NvimTree", text = "File Explorer", separator = true },
      },
    },
  },
  config = function(_, opts)
    -- catppuccin ships a bufferline highlight generator; use it if present.
    local ok, ctp = pcall(require, "catppuccin.groups.integrations.bufferline")
    if ok then
      opts.highlights = ctp.get()
    end
    require("bufferline").setup(opts)
  end,
}
