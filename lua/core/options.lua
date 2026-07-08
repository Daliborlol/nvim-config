-- lua/core/options.lua
-- Editor options, written out explicitly (no framework hiding them). These mirror
-- the NvChad defaults you had muscle memory for.
local opt = vim.opt
local g = vim.g

-- Line numbers -------------------------------------------------------------
opt.number = true -- absolute number on the cursor line
opt.relativenumber = true -- relative numbers elsewhere (you had rnu=true)

-- Clipboard ----------------------------------------------------------------
opt.clipboard = "unnamedplus" -- yank/paste through the system clipboard

-- Indentation --------------------------------------------------------------
opt.expandtab = true -- insert spaces, never hard tabs
opt.shiftwidth = 2 -- one indent step = 2 spaces
opt.tabstop = 2 -- a <Tab> shows as 2 columns
opt.softtabstop = 2 -- <Tab>/<BS> move by 2 in insert mode
opt.smartindent = true -- auto-indent new lines by context

-- Search -------------------------------------------------------------------
opt.ignorecase = true -- case-insensitive search...
opt.smartcase = true -- ...unless the pattern contains an uppercase char

-- UI -----------------------------------------------------------------------
opt.cursorline = true -- highlight the current line...
opt.cursorlineopt = "number" -- ...but only the number column (NvChad look)
opt.signcolumn = "yes" -- always reserve the sign column (no text jitter)
opt.laststatus = 3 -- ONE global statusline (NvChad had this)
opt.showmode = false -- mode is shown in lualine instead
opt.termguicolors = true -- 24-bit colour (required by catppuccin)
opt.scrolloff = 8 -- keep 8 lines of context around the cursor
opt.mouse = "a" -- mouse enabled in all modes

-- Splits -------------------------------------------------------------------
opt.splitbelow = true -- :split opens below
opt.splitright = true -- :vsplit opens to the right
opt.splitkeep = "screen" -- keep visible text stable when splitting

-- Files / responsiveness ---------------------------------------------------
opt.undofile = true -- persistent undo (in ~/.local/state/nvim-fresh)
opt.updatetime = 250 -- faster CursorHold (gitsigns, diagnostics)
opt.timeoutlen = 400 -- mapped-sequence timeout (which-key popup speed)

-- NvChad-flavoured niceties ------------------------------------------------
opt.fillchars = { eob = " " } -- hide ~ on empty lines
opt.shortmess:append "sI" -- quieter search-count + skip the intro screen

-- Silence :checkhealth for language providers we don't use -----------------
g.loaded_perl_provider = 0
g.loaded_ruby_provider = 0
