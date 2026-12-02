-- lua/plugins/lint.lua
-- Async linting. phpstan is installed via mason; shellcheck is a system package.
return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require "lint"
    lint.linters_by_ft = {
      php = { "phpstan" },
      sh = { "shellcheck" },
    }
    -- Lint on open and save only. BufEnter/InsertLeave fired phpstan on every
    -- buffer switch and every <Esc>; each new trigger cancels the run in flight,
    -- and phpstan 2.2.5 leaked its worker process on cancel (OOM, 2026-12-02).
    -- Only real files: octo:// review panes etc. are buftype=nofile.
    local aug = vim.api.nvim_create_augroup("nvim_lint", { clear = true })
    vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
      group = aug,
      callback = function(ev)
        if vim.bo[ev.buf].buftype == "" then
          require("lint").try_lint()
        end
      end,
    })
  end,
}
