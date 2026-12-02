-- lua/core/review_tour.lua
-- Walk a PR's "review tour" in octo's review diff, in the author's order.
--
-- A tour is a set of PR review comments whose body starts with
-- "🧭 <n>/<total> **[priority]** note", plus one review whose body starts with
-- "## 🧭 Review tour" and lists one summary line per stop. octo already shows
-- the comments as threads, but its ]t / [t stay inside one file and its file
-- panel is alphabetical. This adds a tour panel next to octo's file panel.
--
-- Inside an active octo review (:Octo review start / <leader>or):
--   <leader>ot  toggle the tour panel   <leader>oT  refetch the tour
--   ]T / [T     next / previous stop
-- In the panel:
--   <CR> / o    go to the stop          <space><space>  toggle "done"
--   R           refetch                 q               close the panel
--   <space>b    hide/show octo's files  <space>e        focus octo's files
local M = {}

local ns = vim.api.nvim_create_namespace "review_tour"

-- One tour at a time; `done` survives refetches of the same PR.
local state = { key = nil, stops = {}, idx = 0, done = {}, buf = nil, win = nil }

local function set_hl()
  local link = {
    ReviewTourHeader = "Title",
    ReviewTourCritical = "DiagnosticError",
    ReviewTourNormal = "DiagnosticWarn",
    ReviewTourSkim = "Comment",
    ReviewTourDone = "DiagnosticOk",
    ReviewTourCurrent = "Special",
    ReviewTourPath = "Directory",
    ReviewTourDim = "Comment",
  }
  for group, target in pairs(link) do
    vim.api.nvim_set_hl(0, group, { link = target, default = true })
  end
end

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "Review tour" })
end

local function current_review(quiet)
  local ok, reviews = pcall(require, "octo.reviews")
  local review = ok and reviews.get_current_review() or nil
  if not review and not quiet then
    notify("No active octo review. Start one with <leader>or first.", vim.log.levels.WARN)
  end
  return review
end

local function gh_lines(endpoint, jq)
  local res = vim.system({ "gh", "api", "--paginate", endpoint, "--jq", jq }, { text = true }):wait()
  if res.code ~= 0 then
    notify("gh api failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
    return nil
  end
  local out = {}
  for line in res.stdout:gmatch "[^\n]+" do
    local ok, v = pcall(vim.json.decode, line, { luanil = { object = true } })
    if ok then table.insert(out, v) end
  end
  return out
end

-- Summary line per stop from the newest "## 🧭" review body: "N. `path:x-y` **[prio]** summary"
local function fetch_summaries(pr)
  local reviews = gh_lines(
    ("repos/%s/pulls/%d/reviews"):format(pr.repo, pr.number),
    '.[] | select(.body | startswith("## 🧭")) | {id, body}'
  ) or {}
  local newest
  for _, r in ipairs(reviews) do
    if not newest or r.id > newest.id then newest = r end
  end
  local summaries = {}
  if newest then
    for line in newest.body:gmatch "[^\n]+" do
      local n, summary = line:match "^%s*(%d+)%.%s.-%*%*%[%a+%]%*%*%s*(.+)$"
      if n then summaries[tonumber(n)] = vim.trim(summary) end
    end
  end
  return summaries
end

local function fetch(pr)
  local comments = gh_lines(
    ("repos/%s/pulls/%d/comments"):format(pr.repo, pr.number),
    '.[] | select(.body | startswith("🧭"))'
  )
  if not comments then return nil end
  local summaries = fetch_summaries(pr)

  local by_n = {}
  for _, c in ipairs(comments) do
    local n = c.body:match "^🧭%s*(%d+)%s*/%s*%d+"
    n = tonumber(n)
    -- If a tour was re-posted without cleaning up, keep the newest comment per stop.
    if n and (not by_n[n] or c.id > by_n[n].id) then
      local note = vim.trim((c.body:gsub("^🧭[^%*]*%*%*%[%a+%]%*%*", ""):gsub("%s+", " ")))
      by_n[n] = {
        id = c.id,
        n = n,
        path = c.path,
        side = c.side or "RIGHT",
        line = c.start_line or c.line,
        last_line = c.line,
        outdated = c.line == nil,
        fallback_line = c.original_start_line or c.original_line,
        priority = (c.body:match "%[(%a+)%]" or ""):lower(),
        summary = summaries[n] or note:match "^(.-[%.%?!])%s" or note,
      }
    end
  end

  local stops = vim.tbl_values(by_n)
  table.sort(stops, function(a, b) return a.n < b.n end)
  return stops
end

local function load(review, refresh)
  local pr = review.pull_request
  local key = pr.repo .. "#" .. pr.number
  if refresh or state.key ~= key or #state.stops == 0 then
    local stops = fetch(pr)
    if not stops then return nil end
    if state.key ~= key then
      state.done, state.idx = {}, 0
    end
    state.key, state.stops = key, stops
  end
  if #state.stops == 0 then
    notify("This PR has no 🧭 tour comments.", vim.log.levels.WARN)
    return nil
  end
  return state.stops
end

---------------------------------------------------------------------------
-- Panel
---------------------------------------------------------------------------

local function panel_open()
  return state.win and vim.api.nvim_win_is_valid(state.win)
end

local HEADER = 2 -- title line + blank line before the first stop

local PRIO = {
  critical = { "!", "ReviewTourCritical" },
  normal = { "·", "ReviewTourNormal" },
  skim = { "~", "ReviewTourSkim" },
}

local function render()
  if not (state.buf and vim.api.nvim_buf_is_valid(state.buf)) then return end
  local lines, marks = {}, {}
  local done_count = 0
  for _, s in ipairs(state.stops) do
    if state.done[s.id] then done_count = done_count + 1 end
  end
  local pr = state.key and state.key:match "#(%d+)$" or "?"
  lines[1] = ("🧭 Review tour  PR #%s   %d/%d done"):format(pr, done_count, #state.stops)
  table.insert(marks, { 0, 0, #lines[1], "ReviewTourHeader" })
  lines[2] = ""

  local name_w = 0
  for _, s in ipairs(state.stops) do
    local loc = ("%s:%s"):format(vim.fn.fnamemodify(s.path, ":t"), s.line or "?")
    s._loc = loc
    name_w = math.max(name_w, vim.fn.strdisplaywidth(loc))
  end
  name_w = math.min(name_w, 48)

  for i, s in ipairs(state.stops) do
    local row = HEADER + i - 1
    local status = state.done[s.id] and "✓" or (i == state.idx and "▶" or " ")
    local prio = PRIO[s.priority] or { "?", "ReviewTourDim" }
    local num = ("%2d."):format(s.n)
    local loc = s._loc
    local pad = math.max(1, name_w - vim.fn.strdisplaywidth(loc) + 2)
    local flag = s.outdated and "(outdated) " or ""
    local line = ("%s %s %s %s%s%s%s"):format(status, num, prio[1], loc, (" "):rep(pad), flag, s.summary)
    lines[#lines + 1] = line

    local col = 0
    local function mark(len, hl)
      table.insert(marks, { row, col, col + len, hl })
      col = col + len + 1
    end
    mark(#status, state.done[s.id] and "ReviewTourDone" or "ReviewTourCurrent")
    mark(#num, "ReviewTourDim")
    mark(#prio[1], prio[2])
    mark(#loc, state.done[s.id] and "ReviewTourDim" or "ReviewTourPath")
    col = col - 1 + pad
    if flag ~= "" then mark(#flag - 1, "DiagnosticWarn") end
    table.insert(marks, { row, col, #line, state.done[s.id] and "ReviewTourDim" or "Normal" })
  end

  vim.bo[state.buf].modifiable = true
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
  vim.bo[state.buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(state.buf, ns, 0, -1)
  for _, m in ipairs(marks) do
    pcall(vim.api.nvim_buf_set_extmark, state.buf, ns, m[1], m[2], { end_col = m[3], hl_group = m[4] })
  end
  if panel_open() and state.idx > 0 then
    pcall(vim.api.nvim_win_set_cursor, state.win, { HEADER + state.idx, 0 })
  end
end

local function stop_at_cursor()
  if not panel_open() then return nil end
  local row = vim.api.nvim_win_get_cursor(state.win)[1]
  local idx = row - HEADER
  if idx >= 1 and idx <= #state.stops then return idx end
end

local jump -- forward declaration

local function ensure_buf()
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then return state.buf end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "hide"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "octo_review_tour"
  pcall(vim.api.nvim_buf_set_name, buf, "ReviewTour")

  local function bmap(lhs, fn, desc)
    vim.keymap.set("n", lhs, fn, { buffer = buf, nowait = true, silent = true, desc = desc })
  end
  local function go()
    local idx = stop_at_cursor()
    local review = current_review()
    if idx and review then jump(review, idx) end
  end
  bmap("<CR>", go, "Review tour: go to stop")
  bmap("o", go, "Review tour: go to stop")
  bmap("<2-LeftMouse>", go, "Review tour: go to stop")
  bmap("<localleader><space>", function()
    local idx = stop_at_cursor()
    if not idx then return end
    local id = state.stops[idx].id
    state.done[id] = not state.done[id] or nil
    local row = vim.api.nvim_win_get_cursor(state.win)[1]
    render()
    pcall(vim.api.nvim_win_set_cursor, state.win, { math.min(row + 1, HEADER + #state.stops), 0 })
  end, "Review tour: toggle done")
  bmap("R", function()
    local review = current_review()
    if review and load(review, true) then render() end
  end, "Review tour: refetch")
  bmap("q", function() M.close() end, "Review tour: close")
  -- Same keys as octo's diff panes; here they would otherwise hit the global
  -- <leader>b (:enew, replacing this panel) and <leader>e (nvim-tree).
  bmap("<localleader>b", function()
    local review = current_review()
    if review then review.layout.file_panel:toggle() end
  end, "Review tour: hide/show changed files panel")
  bmap("<localleader>e", function()
    local review = current_review()
    if review then review.layout.file_panel:focus(true) end
  end, "Review tour: focus changed files panel")

  state.buf = buf
  return buf
end

function M.close()
  if panel_open() then pcall(vim.api.nvim_win_close, state.win, true) end
  state.win = nil
end

function M.open(refresh)
  local review = current_review()
  if not review then return end
  if not load(review, refresh) then return end
  set_hl()
  ensure_buf()

  if not panel_open() then
    local layout = review.layout
    if vim.api.nvim_get_current_tabpage() ~= layout.tabpage then
      vim.api.nvim_set_current_tabpage(layout.tabpage)
    end
    local fp = layout.file_panel
    local height = math.min(#state.stops + HEADER, 15)
    if fp and fp:is_open() then
      -- Sit to the right of octo's (bottom) file panel.
      state.win = vim.api.nvim_open_win(state.buf, false, { split = "right", win = fp.winid })
      if vim.api.nvim_win_get_height(fp.winid) < height then
        pcall(vim.api.nvim_win_set_height, fp.winid, height)
      end
    else
      -- File panel hidden: full-width bottom split, like octo's own panel.
      state.win = vim.api.nvim_open_win(state.buf, false, { split = "below", win = -1, height = height })
    end
    local wo = vim.wo[state.win]
    wo.number, wo.relativenumber, wo.signcolumn = false, false, "no"
    wo.wrap, wo.cursorline, wo.winfixheight, wo.spell = false, true, true, false
    wo.foldcolumn, wo.list = "0", false
  end

  render()
  vim.api.nvim_set_current_win(state.win)
  if state.idx == 0 then
    pcall(vim.api.nvim_win_set_cursor, state.win, { HEADER + 1, 0 })
  end
end

function M.toggle(refresh)
  if panel_open() and not refresh then
    M.close()
  else
    M.open(refresh)
  end
end

---------------------------------------------------------------------------
-- Navigation
---------------------------------------------------------------------------

jump = function(review, idx)
  local stop = state.stops[idx]
  local layout = review.layout
  local file
  for _, f in ipairs(layout.files) do
    if f.path == stop.path then
      file = f
      break
    end
  end
  if not file then
    notify(("Stop %d: %s is not in this review's diff."):format(stop.n, stop.path), vim.log.levels.WARN)
    return
  end

  state.idx = idx
  local left = stop.side == "LEFT"
  layout:set_current_file(file, left and "left" or "right")
  local win = left and layout.left_winid or layout.right_winid
  vim.api.nvim_set_current_win(win)
  local lnum = stop.line or stop.fallback_line or 1
  lnum = math.max(1, math.min(lnum, vim.api.nvim_buf_line_count(vim.api.nvim_win_get_buf(win))))
  vim.api.nvim_win_set_cursor(win, { lnum, 0 })
  vim.cmd "normal! zt"
  -- Open the thread split now instead of waiting for the next CursorMoved.
  vim.schedule(function()
    pcall(require("octo.reviews.thread-panel").show_review_threads, false)
  end)
  render()

  if stop.outdated then
    notify(("Stop %d is outdated: the line may have moved."):format(stop.n), vim.log.levels.WARN)
  end
end

function M.step(delta)
  local review = current_review()
  if not review then return end
  local stops = load(review, false)
  if not stops then return end
  local idx = state.idx + delta
  if idx < 1 or idx > #stops then
    notify(delta > 0 and "End of the tour." or "Start of the tour.")
    return
  end
  jump(review, idx)
end

return M
