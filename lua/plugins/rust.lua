-- lua/plugins/rust.lua
-- Rust filetype support + rustfmt on save. (rust_analyzer LSP is in lua/lsp/init.lua.)
return {
  "rust-lang/rust.vim",
  ft = { "rust" },
  init = function()
    vim.g.rustfmt_autosave = 1
  end,
}
