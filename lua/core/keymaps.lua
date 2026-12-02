-- lua/core/keymaps.lua
-- Global editor maps. Leader is set in init.lua BEFORE this file loads.
-- Plugin maps (telescope <leader>f*, nvim-tree, harpoon, gitsigns, <leader>fm)
-- live in each lua/plugins/*.lua so the plugin loads on first use.
local map = vim.keymap.set

-- === Your personal maps (kept from the old mappings.lua) ==================
map("n", ";", ":", { desc = "Enter command mode" }) -- : without Shift
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- === Window navigation (NvChad) ==========================================
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- === Clear search highlight on <Esc> (NvChad) ============================
map("n", "<Esc>", "<cmd>noh<CR>", { desc = "Clear search highlight" })

-- === Save / yank-whole-file (NvChad) =====================================
-- (<C-s> needs `stty -ixon` in ~/.zshrc or the terminal swallows it.)
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<C-c>", "<cmd>%y+<CR>", { desc = "Copy whole file to clipboard" })

-- === Copy (yank) current file path =======================================
-- On <leader>y*, not <leader>c*: rust buffers map <leader>cr/cb/ct/ck to
-- cargo commands (lua/plugins/rust.lua), which would shadow <leader>cr here.
local function copy_path(mods)
  local path = vim.fn.expand("%" .. mods)
  vim.fn.setreg("+", path)
  vim.notify("Copied: " .. path)
end
map("n", "<leader>yp", function() copy_path(":p") end, { desc = "Yank absolute file path" })
map("n", "<leader>yr", function() copy_path(":.") end, { desc = "Yank relative file path" })

-- === Number toggles (NvChad) =============================================
map("n", "<leader>n", "<cmd>set nu!<CR>", { desc = "Toggle line number" })
map("n", "<leader>rn", "<cmd>set rnu!<CR>", { desc = "Toggle relative number" })

-- === Buffers (NvChad tabufline muscle memory) ============================
-- <Tab>/<S-Tab> cycle buffers; bufferline.nvim renders the tabs.
map("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>b", "<cmd>enew<CR>", { desc = "New buffer" })
map("n", "<leader>x", function() -- close buffer, keep window/layout
  local cur = vim.api.nvim_get_current_buf()
  pcall(vim.cmd, "bprevious")
  if vim.api.nvim_get_current_buf() == cur then
    vim.cmd "enew"
  end
  pcall(vim.api.nvim_buf_delete, cur, {})
end, { desc = "Close buffer" })

-- === Comment toggle: built into Neovim 0.11+ (gc / gcc) ==================
-- remap=true is required because gcc/gc are themselves <Plug>-style maps.
map("n", "<leader>/", "gcc", { desc = "Toggle comment", remap = true })
map("x", "<leader>/", "gc", { desc = "Toggle comment", remap = true })

-- === Diagnostics (NvChad <leader>ds) =====================================
-- Buffer-local LSP maps (gd/K/rename/code-action/...) are added on LspAttach
-- in lua/lsp/init.lua. This one is global.
map("n", "<leader>ds", vim.diagnostic.setloclist, { desc = "Diagnostics -> loclist" })

-- NOTE: <leader>fm (format via conform) lives in lua/plugins/conform.lua.

-- === Review tour (🧭 comments) inside an octo review — see core/review_tour.lua
map("n", "<leader>ot", function() require("core.review_tour").toggle(false) end, { desc = "Octo: toggle review tour panel" })
map("n", "<leader>oT", function() require("core.review_tour").open(true) end, { desc = "Octo: refetch review tour" })
map("n", "]T", function() require("core.review_tour").step(1) end, { desc = "Review tour: next stop" })
map("n", "[T", function() require("core.review_tour").step(-1) end, { desc = "Review tour: previous stop" })
