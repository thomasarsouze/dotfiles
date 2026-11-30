local M = {}

local FOLD_FT = { "markdown", "markdown.mdx", "quarto", "rmd" }

local function get_lines(lnum, count)
  return vim.api.nvim_buf_get_lines(0, lnum - 1, lnum - 1 + count, false)
end

-- fence character at line start (` or ~), nil if none (needs 3+ marks)
local function fence_at(line)
  local bt = line:match("^%s*(`+)")
  if bt and #bt >= 3 then
    return "`"
  end
  local ti = line:match("^%s*(~+)")
  if ti and #ti >= 3 then
    return "~"
  end
  return nil
end

-- true when `line` is a closing fence of character `fc` (marks only, trailing spaces ok)
local function is_close(line, fc)
  if fc == "`" then
    local bt = line:match("^%s*(`+)")
    return bt and #bt >= 3 and line:match("^%s*`+%s*$") ~= nil
  end
  local ti = line:match("^%s*(~+)")
  return ti and #ti >= 3 and line:match("^%s*~+%s*$") ~= nil
end

-- true when the line at `lnum` is inside a fenced code block (``` or ~~~)
local function in_code_block(lnum)
  local tick = vim.b._folds_tick
  local ct = vim.b.changedtick
  local mask = vim.b._folds_mask
  if tick ~= ct or not mask then
    local last = vim.api.nvim_buf_line_count(0)
    local lines = get_lines(1, last)
    mask = {}
    local in_fence, fence_char = false, nil
    for i, line in ipairs(lines) do
      if in_fence then
        if is_close(line, fence_char) then
          in_fence, fence_char = false, nil
          mask[i] = false
        else
          mask[i] = true
        end
      else
        mask[i] = false
        local fchar = fence_at(line)
        if fchar then
          in_fence, fence_char = true, fchar
        end
      end
    end
    vim.b._folds_mask = mask
    vim.b._folds_tick = ct
  end
  return mask[lnum] == true
end

-- heading level (1-6) of a line, nil if not a heading
function M.heading_level(lnum)
  if in_code_block(lnum) then
    return nil
  end
  local line = get_lines(lnum, 1)[1]
  if not line then
    return nil
  end
  -- ATX headings: 1-6 #, then space or EOL
  local h = line:match("^%s*(#+)%s+") or line:match("^%s*(#+)$")
  if h and #h <= 6 then
    return #h
  end
  -- Setext headings: === (h1) / --- (h2), only when underlining a text line
  local prev = get_lines(lnum - 1, 1)[1]
  if prev and prev:match("%S") then
    if line:match("^%s*=+%s*$") then
      return 1
    end
    if line:match("^%s*-+%s*$") then
      return 2
    end
  end
  return nil
end

-- foldexpr: fold level per line (1-6 for headings, otherwise inherit)
function M.foldexpr(lnum)
  local lvl = M.heading_level(lnum)
  if lvl then
    return lvl
  end
  return "="
end

-- range of the section under the current heading: [start, fin]
-- (from the heading at/above the cursor to the next heading of same or higher level)
function M.block_range()
  local cur = vim.api.nvim_win_get_cursor(0)[1]
  local last = vim.api.nvim_buf_line_count(0)
  local start, base = cur, nil
  for l = cur, 1, -1 do
    local lvl = M.heading_level(l)
    if lvl then
      start, base = l, lvl
      break
    end
  end
  if not base then
    return 1, last
  end
  local fin = last
  for l = start + 1, last do
    local lvl = M.heading_level(l)
    if lvl and lvl <= base then
      fin = l - 1
      break
    end
  end
  return start, fin
end

-- zN: fold the whole file at heading level N
function M.fold_at_level(n)
  vim.cmd("normal! zR")
  vim.opt_local.foldlevel = n
end

-- \zN: fold the current section at heading level N (rest of the file untouched)
function M.fold_block_at_level(n)
  local s, e = M.block_range()
  local base = M.heading_level(s) or 0
  vim.cmd(string.format("%dnormal! zO", s))
  if n < base then
    vim.cmd(string.format("%dnormal! zc", s))
    return
  end
  local prev = vim.fn.foldlevel(s - 1)
  for l = s, e do
    local fl = vim.fn.foldlevel(l)
    if fl > prev and fl > n then
      vim.cmd(string.format("%dnormal! zc", l))
    end
    prev = fl
  end
end

function M.setup()
  local group = vim.api.nvim_create_augroup("config_folds", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = FOLD_FT,
    callback = function(args)
      local buf = args.buf
      vim.opt_local.foldmethod = "expr"
      vim.opt_local.foldexpr = "v:lua.require('config.folds').foldexpr(v:lnum)"
      vim.opt_local.foldlevel = 99
      vim.opt_local.foldcolumn = "1"
      for n = 1, 6 do
        vim.keymap.set("n", "z" .. n, function()
          M.fold_at_level(n)
        end, { buffer = buf, desc = ("Fold file at heading level %d"):format(n) })
        vim.keymap.set("n", "<LocalLeader>z" .. n, function()
          M.fold_block_at_level(n)
        end, { buffer = buf, desc = ("Fold block at heading level %d"):format(n) })
      end
    end,
  })
end

return M
