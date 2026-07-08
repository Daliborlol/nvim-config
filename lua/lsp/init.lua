-- lua/lsp/init.lua
-- Native LSP wiring (Neovim 0.11+ vim.lsp.config / vim.lsp.enable). This replaces
-- everything NvChad's require("nvchad.configs.lspconfig").defaults() used to do:
--   * global completion capabilities on every server
--   * buffer-local LSP keymaps via an LspAttach autocmd
--   * diagnostics presentation
--   * configuring + enabling lua_ls
-- nvim-lspconfig is kept ONLY for its bundled lsp/<name>.lua data files (default
-- cmd / root_markers / filetypes that vim.lsp.enable reads). We never call
-- require("lspconfig").<server>.setup — this is the modern native flow.

-- 1. Global capabilities: fold blink's completion capabilities into every server.
--    get_lsp_capabilities() already includes vim.lsp.protocol defaults.
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

-- 2. Diagnostics presentation (NvChad configured this; re-add it explicitly).
vim.diagnostic.config {
  virtual_text = { spacing = 2, source = "if_many" },
  severity_sort = true,
  underline = true,
  float = { border = "rounded", source = "if_many" },
}

-- 3. Buffer-local keymaps on attach. Neovim 0.11+ already ships defaults:
--    grn rename, gra code action, grr references, gri implementation,
--    gO document symbol, K hover, <C-s> signature (insert), [d / ]d diagnostics.
--    We add the navigation maps that are NOT default + a couple of leader aliases.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "LSP: " .. desc })
    end

    map("n", "gd", vim.lsp.buf.definition, "Goto definition")
    map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
    map("n", "gy", vim.lsp.buf.type_definition, "Goto type definition")
    map("n", "K", function()
      vim.lsp.buf.hover()
    end, "Hover")
    map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "gl", vim.diagnostic.open_float, "Line diagnostics")

    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method "textDocument/inlayHint" then
      map("n", "<leader>ih", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf }, { bufnr = buf })
      end, "Toggle inlay hints")
    end
  end,
})

-- 4. Servers that work with the stock lsp/<name>.lua data files, no extra opts.
local servers = {
  "html", "cssls", "pyright", "clangd", "ts_ls",
  "rust_analyzer", "texlab", "yamlls", "lua_ls",
}

-- lua_ls: LuaJIT runtime + recognise the `vim` global. lazydev.nvim (see
-- lua/plugins/lsp.lua) supplies the Neovim runtime library on demand so editing
-- this very config gets full completion.
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { checkThirdParty = false },
      diagnostics = { globals = { "vim" } },
      format = { enable = false }, -- stylua (via conform) owns Lua formatting
    },
  },
})

-- ---- intelephense (PHP) — ported verbatim from the old configs/lspconfig.lua --

-- intelephense: PHP license key + force the project root to the cwd.
local function get_intelephense_license()
  local f = io.open(os.getenv "HOME" .. "/intelephense/license.txt", "rb")
  if not f then
    return ""
  end
  local content = f:read "*a"
  f:close()
  return string.gsub(content, "%s+", "")
end

-- neoconf does NOT deliver settings under Neovim's native vim.lsp.config/enable
-- flow (it only hooks the legacy require("lspconfig").setup path). So read the
-- project's .neoconf.json ourselves and expand its dotted keys into the nested
-- table the LSP expects:
--   "intelephense.files.exclude" -> { intelephense = { files = { exclude = ... } } }
local function expand_dotted(flat)
  local out = {}
  for key, value in pairs(flat or {}) do
    local node = out
    local parts = vim.split(key, ".", { plain = true })
    for i = 1, #parts - 1 do
      node[parts[i]] = node[parts[i]] or {}
      node = node[parts[i]]
    end
    node[parts[#parts]] = value
  end
  return out
end

local function project_intelephense_settings()
  local f = io.open(vim.uv.cwd() .. "/.neoconf.json", "rb")
  if not f then
    return vim.empty_dict()
  end
  local ok, data = pcall(vim.json.decode, f:read "*a")
  f:close()
  local flat = ok and data and data.lspconfig and data.lspconfig.intelephense
  if not flat then
    return vim.empty_dict()
  end
  return expand_dotted(flat) -- { intelephense = { files=..., environment=..., diagnostics=... } }
end

vim.lsp.config("intelephense", {
  init_options = {
    licenceKey = get_intelephense_license(),
    -- /tmp is tmpfs, so the default index cache is wiped every reboot, forcing a
    -- full re-index each boot. Keep the workspace index on persistent storage.
    storagePath = os.getenv "HOME" .. "/.cache/intelephense",
  },
  -- Neovim 0.11+ async root_dir form; mirrors the old `return vim.loop.cwd()`.
  root_dir = function(bufnr, on_dir)
    -- Do NOT attach to synthetic URI buffers (octo://, fugitive://, diffview://…).
    -- They are nofile snapshots, not real files: attaching there makes go-to-def
    -- reload the octo:// buffer and trip octo's BufReadCmd (crash), and wipes the
    -- buffer's syntax highlighting. Only attach for real on-disk files.
    local bufname = vim.api.nvim_buf_get_name(bufnr)
    if bufname:match "^%w+://" then
      return
    end
    on_dir(vim.uv.cwd())
  end,
  -- Delivered via native workspace/configuration (section "intelephense").
  settings = project_intelephense_settings(),
})

-- ---- hls (Haskell) — explicit wrapper cmd + ghcup PATH ----------------------
vim.lsp.config("hls", {
  cmd = { "haskell-language-server-wrapper", "--lsp" },
  cmd_env = {
    PATH = os.getenv "HOME" .. "/.ghcup/bin:" .. os.getenv "PATH",
  },
  settings = {
    haskell = {
      serverExecutablePath = "/usr/bin/haskell-language-server-wrapper",
    },
  },
})

-- ---- jsonls — schemastore catalog + EspoCRM schemas -------------------------
vim.lsp.config("jsonls", {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas {
        extra = require("lsp.espocrm.jsonschema").getEspoSchema(),
      },
      validate = { enable = true },
    },
  },
})

-- 5. Enable everything (lua_ls is in `servers`).
vim.lsp.enable(servers)
vim.lsp.enable { "intelephense", "hls", "jsonls" }
