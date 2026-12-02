-- lua/plugins/markdown.lua
-- Read pi's teaching logs (~/uni/learn/*.md) the way Obsidian would: rendered
-- markdown, LaTeX as unicode, and the `![[viz-*.png|500]]` diagram embeds shown
-- inline via kitty's graphics protocol.
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {
      -- Keep the raw text visible on the line the cursor is on, rendered elsewhere.
      render_modes = { "n", "v", "i", "c" },
      anti_conceal = { enabled = true },
      latex = { enabled = true }, -- needs `latex2text` (pip install pylatexenc)
      link = { wiki = { icon = "󱗖 ", highlight = "RenderMarkdownLink" } },
      code = { width = "block", right_pad = 2 },
      heading = { width = "block", left_pad = 1, right_pad = 1 },
    },
  },
  {
    -- Only the image module: inline PNGs in the terminal. Everything else off.
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      image = {
        enabled = true,
        doc = { inline = true, float = true, max_width = 80, max_height = 40 },
        -- render-markdown already turns $...$ into unicode via latex2text.
        -- Leaving this on renders the SAME expression a second time as an
        -- oversized image on top of it, which wrecks line spacing.
        math = { enabled = false },
        -- Obsidian-style `![[name.png]]`: resolve by filename anywhere under
        -- the note's project root, which is where the makers drop them (viz/).
        resolve = function(file, src)
          if src:match "^%a+://" or src:match "^/" then
            return src
          end
          local root = vim.fs.root(file, { ".pi", ".git" }) or vim.fs.dirname(file)
          local hits = vim.fs.find(vim.fs.basename(src), { path = root, type = "file", limit = 1 })
          return hits[1]
        end,
      },
    },
  },
}
