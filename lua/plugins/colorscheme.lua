-- lua/plugins/colorscheme.lua
-- Standalone catppuccin (replaces base46's compiled catppuccin). This is the whole
-- theming story now — no dofile(base46_cache) anywhere.
--
-- IMPORTANT INVARIANT: never set `fg` on any Diff* group. catppuccin defines
-- DiffAdd/DiffChange/DiffText/DiffDelete as BACKGROUND-ONLY, which is exactly why
-- syntax colours show through on changed lines and the old monochrome-diff bug
-- (base46 painted a near-white fg over syntax) cannot recur.
return {
  "catppuccin/nvim",
  name = "catppuccin", -- lazy dir becomes "catppuccin", not "nvim"
  lazy = false, -- main colorscheme: never lazy
  priority = 1000, -- load before everything else
  opts = {
    flavour = "mocha", -- dark default (others: latte / frappe / macchiato)
    background = { dark = "mocha", light = "latte" },
    transparent_background = false,
    integrations = {
      treesitter = true,
      telescope = true,
      gitsigns = true,
      which_key = true,
      nvimtree = true,
      mason = true,
      harpoon = true,
      indent_blankline = { enabled = true },
      native_lsp = { enabled = true },
      blink_cmp = true,
      -- octo + diffview are NOT enabled by default; turn them on so the review
      -- panels look native. They only theme chrome + diff BACKGROUNDS (bg-only),
      -- so they can never reintroduce the monochrome bug.
      octo = true,
      diffview = true,
    },
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme "catppuccin"
  end,
}
