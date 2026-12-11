--------------------------------------------------------------------------------
-- mini.pairs (https://github.com/nvim-mini/mini.pairs)
-- Typing an opening ( [ { " ' ` inserts the closing one too; typing the
-- closing one when it's next just moves over it; <BS> between a pair deletes
-- both; <CR> between brackets splits them over lines (via config/completion.lua,
-- whose <CR> mapping calls MiniPairs.cr()). <leader>up toggles auto-pairing.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/nvim-mini/mini.pairs" })

local pairs = require("mini.pairs")
pairs.setup({
  modes = { insert = true, command = true, terminal = false },
})

-- Smarter opening, ported from LazyVim: wrap MiniPairs.open, which every
-- opening key calls, and sometimes insert just the opening character.
local skip_next = "[%w%%%'%[%\"%.%`%$]" -- next char: word char, quote, [ . ` $ %
local skip_ts = { "string" } -- treesitter captures to not pair inside

local open = pairs.open
---@diagnostic disable-next-line: duplicate-set-field
pairs.open = function(pair, neigh_pattern)
  if vim.fn.getcmdline() ~= "" then -- command line: plain behaviour
    return open(pair, neigh_pattern)
  end
  local o, c = pair:sub(1, 1), pair:sub(2, 2)
  local line = vim.api.nvim_get_current_line()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local next = line:sub(cursor[2] + 1, cursor[2] + 1)
  local before = line:sub(1, cursor[2])

  -- Markdown: typing the third ` of a fence adds the closing fence below
  if o == "`" and vim.bo.filetype == "markdown" and before:match("^%s*``") then
    return "`\n```" .. vim.api.nvim_replace_termcodes("<up>", true, true, true)
  end

  -- Next character is a word char, quote etc.: e.g. ( before $foo
  if next ~= "" and next:match(skip_next) then
    return o
  end

  -- Inside a string (treesitter capture under the cursor)
  local ok, captures = pcall(vim.treesitter.get_captures_at_pos, 0, cursor[1] - 1, math.max(cursor[2] - 1, 0))
  for _, capture in ipairs(ok and captures or {}) do
    if vim.tbl_contains(skip_ts, capture.capture) then
      return o
    end
  end

  -- Before a closing char that has no partner on this line: e.g. typing (
  -- in front of the ) of "foo)" fixes the balance instead of adding another )
  if next == c and c ~= o then
    local _, count_open = line:gsub(vim.pesc(o), "")
    local _, count_close = line:gsub(vim.pesc(c), "")
    if count_close > count_open then
      return o
    end
  end

  return open(pair, neigh_pattern)
end

Snacks.toggle({
  name = "Auto pairs",
  get = function()
    return not vim.g.minipairs_disable
  end,
  set = function(state)
    vim.g.minipairs_disable = not state
  end,
}):map("<leader>up")
