-- lua/core/autocmds.lua
local aug = vim.api.nvim_create_augroup

-- Briefly highlight yanked text (Neovim 0.12 has vim.hl.on_yank).
vim.api.nvim_create_autocmd("TextYankPost", {
  group = aug("fresh_highlight_yank", { clear = true }),
  callback = function()
    vim.hl.on_yank { timeout = 150 }
  end,
})

-- Restore the last cursor position when reopening a file.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = aug("fresh_last_loc", { clear = true }),
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local lines = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= lines then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- octo.nvim creates unnamed swap-backed buffers and then names them
-- ("octo/null" review placeholder, octo://... diff panes and PR buffers). If a
-- previous nvim died uncleanly its swap files stay behind, and the rename
-- raises E325 inside octo: `:Octo review start` aborts with an empty layout.
-- SwapExists does not fire on renames, so mute the ATTENTION check (shortmess
-- A) only while an unnamed buffer gets its first name. Opening real files with
-- :e/:edit is unaffected.
local swap_shortmess
vim.api.nvim_create_autocmd("BufFilePre", {
  group = aug("rename_ignore_stale_swap", { clear = true }),
  callback = function(ev)
    if vim.api.nvim_buf_get_name(ev.buf) == "" then
      swap_shortmess = vim.o.shortmess
      vim.opt.shortmess:append("A")
    end
  end,
})
vim.api.nvim_create_autocmd("BufFilePost", {
  group = "rename_ignore_stale_swap",
  callback = function()
    if swap_shortmess then
      vim.o.shortmess = swap_shortmess
      swap_shortmess = nil
    end
  end,
})
