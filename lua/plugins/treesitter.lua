-- lua/plugins/treesitter.lua
-- nvim-treesitter `main` branch — the Neovim-0.12-native rewrite.
--
-- Why `main` and not `master`: nvim-treesitter was archived (read-only) on
-- 2026-04-03. `master` is frozen WITH the 0.12 directive-API crash that broke
-- Shift-K hover (the old config needed a get_node_text monkeypatch). `main` ships
-- 0.12-correct queries, so that crash is designed out and NO shim is needed here.
--
-- Cost of `main`: it compiles parsers locally, which needs the tree-sitter CLI:
--     sudo pacman -S tree-sitter-cli
-- and it removed the old module system (require('nvim-treesitter.configs')), so
-- highlighting is started per-buffer via core vim.treesitter.start() below.
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main", -- pinned in lazy-lock.json; archived repo won't move
  build = ":TSUpdate",
  lazy = false, -- highlighting is core; load eagerly for reliability
  config = function()
    -- Parsers for every language you touch. `install` compiles via tree-sitter-cli
    -- and skips parsers already present + up-to-date, so it's cheap on later runs.
    local ensure = {
      "php", "phpdoc", "lua", "luadoc", "vim", "vimdoc", "bash",
      "json", "yaml", "toml", "markdown", "markdown_inline",
      "python", "rust", "c", "cpp", "css", "html",
      "javascript", "typescript", "tsx", "haskell", "latex",
      "query", "diff", "git_config", "gitcommit", "regex",
    }
    require("nvim-treesitter").install(ensure)

    -- jsonc has no dedicated parser on the `main` branch (it warned "skipping
    -- unsupported language: jsonc" on every launch). Map the jsonc filetype to
    -- the json parser so those files (tsconfig.json, VS Code settings, …) still
    -- highlight.
    vim.treesitter.language.register("json", "jsonc")

    -- `main` removed `highlight = { enable = true }`; start the highlighter per
    -- buffer on FileType. pcall because not every filetype has an installed parser
    -- (and, until `sudo pacman -S tree-sitter-cli` + a restart, none will).
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("ts_highlight", { clear = true }),
      callback = function(args)
        -- VimTeX needs its own syntax engine for math detection, concealing and
        -- text objects, and warns when treesitter owns highlighting.
        if args.match == "tex" then return end
        pcall(vim.treesitter.start, args.buf)
        -- PHP's runtime indent script (GetPhpIndent) needs the legacy syntax
        -- engine, which treesitter highlighting disables — it then returns 0
        -- for every line (<CR> jumped to column 0). Use treesitter indent
        -- instead for filetypes whose runtime indentexpr is syntax-based.
        if args.match == "php" then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
