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
