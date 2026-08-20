-- lua/plugins/completion.lua
-- blink.cmp — a single plugin replacing the old nvim-cmp + cmp-nvim-lsp/buffer/
-- lua/path + cmp_luasnip stack. Fast, batteries-included, and it exposes
-- get_lsp_capabilities() so the native vim.lsp.config('*') gets completion
-- capabilities without any framework (see lua/lsp/init.lua).
-- Guarded snippet jump for <Tab>/<S-Tab>. blink's plain "snippet_forward"/
-- "snippet_backward" commands fire whenever LuaSnip says jumpable(), which
-- ignores the cursor position — an abandoned session (or one LuaSnip parked on
-- $0 after its row-only region check) would teleport the cursor back to an old
-- placeholder. Only jump when the cursor really sits inside the active
-- snippet's text; otherwise fall through so Tab/S-Tab just indent.
local function snippet_jump(direction)
  return function(cmp)
    local ls = require "luasnip"
    if not ls.locally_jumpable(direction) then
      return -- no session, or cursor not on the snippet's rows
    end
    -- Column-aware region check (LuaSnip's locally_jumpable is row-only).
    -- Mirrors exit_out_of_region: resolve the ROOT snippet, read its extmark.
    local node = ls.session.current_nodes[vim.api.nvim_get_current_buf()]
    local ok, inside = pcall(function()
      local snippet = node.parent and node.parent.snippet or node
      while snippet.parent_node do
        snippet = snippet.parent_node.parent.snippet
      end
      local from, to = snippet.mark:pos_begin_end()
      local cur = vim.api.nvim_win_get_cursor(0)
      local row, col = cur[1] - 1, cur[2]
      return not (
        row < from[1]
        or row > to[1]
        or (row == from[1] and col < from[2])
        or (row == to[1] and col > to[2])
      )
    end)
    if ok and not inside then
      return
    end
    return direction == 1 and cmp.snippet_forward() or cmp.snippet_backward()
  end
end

return {
  "saghen/blink.cmp",
  version = "1.*", -- pulls the prebuilt fuzzy-matcher binary
  dependencies = {
    {
      "L3MON4D3/LuaSnip",
      version = "2.*",
      dependencies = { "rafamadriz/friendly-snippets" },
      config = function()
        require("luasnip").setup {
          -- End the snippet session when the cursor leaves the snippet's
          -- region (o on another line, click elsewhere, ...). Without these,
          -- the session stays jumpable forever and a later <Tab> hits blink's
          -- snippet_forward, teleporting the cursor back to the abandoned
          -- placeholder instead of inserting a tab.
          region_check_events = "CursorMoved,CursorMovedI,InsertEnter",
          delete_check_events = "TextChanged,TextChangedI",
        }
        -- The luasnip preset below bypasses blink's built-in snippet loader,
        -- so friendly-snippets must be loaded through luasnip explicitly.
        require("luasnip.loaders.from_vscode").lazy_load()
      end,
    },
  },
  event = "InsertEnter",
  opts = {
    snippets = { preset = "luasnip" },
    keymap = {
      preset = "default", -- <C-n>/<C-p> select, <C-e> hide
      ["<Tab>"] = { "select_next", snippet_jump(1), "fallback" },
      ["<S-Tab>"] = { "select_prev", snippet_jump(-1), "fallback" },
      ["<C-k>"] = { "accept", "fallback" }, -- accept selection (was signature help)
    },
    appearance = { nerd_font_variant = "mono" },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
    signature = { enabled = true }, -- auto signature help (was on <C-k>)
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 250 },
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
  opts_extend = { "sources.default" },
}
