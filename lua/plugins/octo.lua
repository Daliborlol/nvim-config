-- lua/plugins/octo.lua
-- GitHub PR/issue workflow. Needs the `gh` CLI (installed).
--
-- The old config's monochrome-diff workarounds are GONE here: with treesitter
-- parsers actually installed (php/markdown) and catppuccin's Diff* groups being
-- background-only, review-diff code highlights on its own. We keep only:
--   * nvim-treesitter as a dependency — ordering guarantee. octo builds review
--     panes with nvim_create_buf/bufadd + `filetype detect` (fires FileType, not
--     BufReadPost); having treesitter loaded first means the core FileType ->
--     vim.treesitter.start autocmd is already registered when the panes get their
--     filetype, so code highlights with no extra nudge.
--   * language.register("markdown","octo") — octo:// conversation buffers (ft=octo,
--     no parser of their own) render as markdown. Needs markdown+markdown_inline
--     parsers (the treesitter module installs them).
--   * use_local_fs — backs the head side of a review diff with the real on-disk
--     file (after PR checkout) so the LSP attaches: gd/hover/diagnostics + syntax
--     work. Pairs with the intelephense root_dir guard that refuses ^%w+:// buffers.
--
-- If a review pane ever renders flat, see the documented fallback at the bottom.
return {
  "pwntester/octo.nvim",
  cmd = "Octo",
  ft = "octo",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
    "nvim-tree/nvim-web-devicons",
    "nvim-treesitter/nvim-treesitter",
  },
  keys = {
    { "<leader>op", "<cmd>Octo pr list<cr>", desc = "Octo: list PRs" },
    { "<leader>oo", "<cmd>Octo pr search is:open is:pr review-requested:@me<cr>", desc = "Octo: PRs awaiting my review" },
    { "<leader>oc", "<cmd>Octo pr checkout<cr>", desc = "Octo: checkout PR" },
    { "<leader>or", "<cmd>Octo review start<cr>", desc = "Octo: start review" },
    { "<leader>oR", "<cmd>Octo review submit<cr>", desc = "Octo: submit review" },
    { "<leader>oi", "<cmd>Octo issue list<cr>", desc = "Octo: list issues" },
  },
  opts = {
    picker = "telescope",
    enable_builtin = true,
    use_local_fs = true,
    -- octo's default comment maps are <localleader>ca / <localleader>sa, and
    -- maplocalleader == mapleader == " " here, so they collide with the
    -- buffer-local <leader>ca (code action) that LspAttach sets. On the RIGHT
    -- diff pane use_local_fs makes the buffer a real file -> LSP attaches ->
    -- its map lands last and wins. Move octo's into the <leader>o* namespace.
    mappings = {
      review_diff = {
        add_review_comment = { lhs = "<localleader>oa", desc = "add a new review comment", mode = { "n", "x" } },
        add_review_suggestion = { lhs = "<localleader>os", desc = "add a new review suggestion", mode = { "n", "x" } },
      },
      review_thread = {
        add_comment = { lhs = "<localleader>oa", desc = "add comment" },
        add_suggestion = { lhs = "<localleader>os", desc = "add suggestion" },
      },
      pull_request = {
        add_comment = { lhs = "<localleader>oa", desc = "add comment" },
      },
      issue = {
        add_comment = { lhs = "<localleader>oa", desc = "add comment" },
      },
    },
  },
  config = function(_, opts)
    require("octo").setup(opts)
    pcall(vim.treesitter.language.register, "markdown", "octo")

    -- FALLBACK (commented out): only enable if a review diff pane renders flat.
    -- vim.api.nvim_create_autocmd("BufWinEnter", {
    --   group = vim.api.nvim_create_augroup("octo_review_highlight", { clear = true }),
    --   callback = function(ev)
    --     local b = ev.buf
    --     if not pcall(vim.api.nvim_buf_get_var, b, "octo_diff_props") then return end
    --     local ft = vim.bo[b].filetype
    --     if ft == "" or ft == "octo" then return end
    --     if vim.treesitter.highlighter.active[b] ~= nil then return end
    --     pcall(vim.treesitter.start, b) -- main-branch API; works on file-less octo:// panes
    --   end,
    -- })
  end,
}
