-- lua/plugins/rose-pine.lua
-- ThePrimeagen's theme, added as a SECOND, switchable colorscheme. catppuccin
-- stays the default (set in colorscheme.lua). Flip to this live with:
--   :colorscheme rose-pine        (main / dark)
--   :colorscheme rose-pine-moon   (softer dark)
--   :colorscheme rose-pine-dawn   (light)
--
-- lazy = false so the colorscheme is always registered and `:colorscheme
-- rose-pine` works immediately. We only call setup() here (to register options) —
-- we do NOT apply it, so catppuccin (priority 1000) remains the startup theme.
--
-- For Prime's signature transparent-background look, set
-- styles.transparency = true below (then your terminal bg shows through).
return {
  "rose-pine/neovim",
  name = "rose-pine",
  lazy = false,
  priority = 900, -- below catppuccin's 1000, so catppuccin still wins at startup
  opts = {
    variant = "auto", -- auto = follow &background; or "main"/"moon"/"dawn"
    dark_variant = "main",
    styles = {
      bold = true,
      italic = true,
      transparency = false, -- set true for Prime's transparent-bg look
    },
  },
  config = function(_, opts)
    require("rose-pine").setup(opts)
    -- intentionally NOT calling vim.cmd.colorscheme here.
  end,
}
