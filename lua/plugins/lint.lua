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
    local aug = vim.api.nvim_create_augroup("nvim_lint", { clear = true })
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = aug,
      callback = function()
        require("lint").try_lint()
      end,
    })
  end,
}
