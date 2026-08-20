-- lua/plugins/rust.lua
-- Rust filetype support + rustfmt on save. (rust_analyzer LSP is in lua/lsp/init.lua.)
--
-- Cargo run/build/test/check are wired to buffer-local <leader>c* keymaps that
-- open the command in a bottom terminal split (interactive: stdin works, colors,
-- re-runnable). rust.vim also ships :Crun/:Cbuild/:Ctest if you prefer commands.
--
-- Terminal split behavior:
--  * one split is reused — re-running a cargo map replaces it instead of stacking
--  * cargo runs from the crate root of the file you invoked it in (nearest
--    Cargo.toml), not nvim's cwd; re-runs from inside the split keep that root
--  * when cargo exits you land in NORMAL mode, so j/k/<C-u>/... scroll the output
--    (in terminal-mode the first keypress after exit would close the buffer)
--  * `q` / `:q` / <leader>x close the split, kill a still-running job, and put
--    the cursor back in the window you started cargo from (not nvim-tree)
--  * while cargo is still running, `jk` drops to normal mode (same muscle memory
--    as the insert-mode jk -> Esc map); `i` resumes interacting. Tradeoff: a
--    literal "jk" typed fast into a program's stdin is swallowed by the map —
--    type j, pause, k if a prompt ever needs it
--  * the <leader>c* maps also work inside the split itself, to re-run
return {
  "rust-lang/rust.vim",
  ft = { "rust" },
  init = function()
    vim.g.rustfmt_autosave = 1

    -- State of the single cargo split.
    local term = { buf = nil, win = nil, prev_win = nil, root = nil }

    local function close_term()
      if term.win and vim.api.nvim_win_is_valid(term.win) then
        pcall(vim.api.nvim_win_close, term.win, true)
      end
      if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
        pcall(vim.api.nvim_buf_delete, term.buf, { force = true })
      end
      term.buf, term.win = nil, nil
    end

    local set_cargo_maps -- forward decl; defined below, used for the term buffer too

    local function cargo(sub)
      -- Save pending edits so rust-analyzer / cargo see them ('wall', not 'w':
      -- a crate is usually more than the current buffer).
      vim.cmd "silent! wall"

      -- Remember where to put the cursor back. When re-running from inside
      -- the terminal split, keep the previously remembered window instead.
      local cur_win = vim.api.nvim_get_current_win()
      if cur_win ~= term.win then
        term.prev_win = cur_win
      end

      -- Resolve the crate root from real file buffers only: vim.fs.root on a
      -- terminal buffer would silently search from nvim's cwd instead (wrong
      -- crate in workspaces), so re-runs from the split keep the last root.
      -- A file with no Cargo.toml above it uses its own directory, so cargo's
      -- "could not find Cargo.toml" shows up instead of building a stale root.
      if vim.bo.buftype == "" then
        local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
        term.root = vim.fs.root(0, "Cargo.toml")
          or (dir ~= nil and dir ~= "" and dir ~= "." and dir)
          or vim.fn.getcwd()
      end
      term.root = term.root or vim.fn.getcwd()

      -- Clear last run's autocmds BEFORE closing its window, so the old
      -- WinClosed handler can't steal focus from the split we open next.
      local aug = vim.api.nvim_create_augroup("user_rust_cargo_term", { clear = true })
      close_term()

      vim.cmd "botright 15split"
      term.win = vim.api.nvim_get_current_win()
      vim.wo[term.win].winfixheight = true
      vim.cmd "enew"
      term.buf = vim.api.nvim_get_current_buf()
      vim.bo[term.buf].buflisted = false
      vim.fn.jobstart({ "cargo", sub }, { term = true, cwd = term.root })
      -- Hiding the buffer any way at all (:q, <C-w>q, :edit ...) wipes it and
      -- kills the job — no invisible cargo processes holding ports/locks.
      vim.bo[term.buf].bufhidden = "wipe"

      -- jk -> normal mode while cargo is running (matches the insert-mode map).
      vim.keymap.set("t", "jk", [[<C-\><C-n>]], { buffer = term.buf, desc = "Terminal -> normal mode" })
      -- q / <leader>x close the split; WinClosed below restores focus.
      vim.keymap.set("n", "q", close_term, { buffer = term.buf, desc = "Close cargo terminal" })
      vim.keymap.set("n", "<leader>x", close_term, { buffer = term.buf, desc = "Close cargo terminal" })
      -- Don't let buffer-cycling swap a code buffer into the 15-row split.
      vim.keymap.set("n", "<Tab>", "<nop>", { buffer = term.buf, desc = "No buffer cycling here" })
      vim.keymap.set("n", "<S-Tab>", "<nop>", { buffer = term.buf, desc = "No buffer cycling here" })
      set_cargo_maps(term.buf)

      vim.api.nvim_create_autocmd("TermClose", {
        group = aug,
        buffer = term.buf,
        callback = function(ev)
          -- Drop to normal mode when cargo exits, otherwise the next keypress
          -- closes the buffer instead of scrolling it.
          if vim.api.nvim_get_current_buf() == ev.buf then
            vim.cmd "stopinsert"
          end
        end,
      })

      vim.api.nvim_create_autocmd("WinClosed", {
        group = aug,
        pattern = tostring(term.win),
        once = true,
        callback = function()
          vim.schedule(function()
            -- Skip if a new cargo split already took over (re-run case).
            if term.win and vim.api.nvim_win_is_valid(term.win) then
              return
            end
            if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
              pcall(vim.api.nvim_buf_delete, term.buf, { force = true })
            end
            term.buf, term.win = nil, nil
            if term.prev_win and vim.api.nvim_win_is_valid(term.prev_win) then
              vim.api.nvim_set_current_win(term.prev_win)
            end
          end)
        end,
      })

      vim.cmd "startinsert"
    end

    set_cargo_maps = function(buf)
      local function map(lhs, sub, desc)
        vim.keymap.set("n", lhs, function()
          cargo(sub)
        end, { buffer = buf, desc = "Cargo: " .. desc })
      end
      map("<leader>cr", "run", "run")
      map("<leader>cb", "build", "build")
      map("<leader>ct", "test", "test")
      map("<leader>ck", "check", "check")
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "rust",
      group = vim.api.nvim_create_augroup("user_rust_cargo", { clear = true }),
      callback = function(ev)
        set_cargo_maps(ev.buf)
      end,
    })
  end,
}
