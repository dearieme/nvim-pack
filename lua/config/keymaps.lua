--------------------------------------------------------------------------------
-- Keymaps
-- Neovim 0.11+ already provides [b ]b (buffers), [q ]q (quickfix), [d ]d
-- (diagnostics), gc (comment) and <C-l> (clear hlsearch + diffupdate + redraw).
--------------------------------------------------------------------------------
local map = vim.keymap.set

-- Up/down by screen line when wrapped, but by real line with a count (5j)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up" })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down" })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up" })

-- Windows
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" }) -- replaces default <C-l>; use <Esc> to clear hlsearch
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })
map("n", "<leader>-", "<C-w>s", { desc = "Split window below" })
map("n", "<leader>|", "<C-w>v", { desc = "Split window right" })
map("n", "<leader>wd", "<C-w>c", { desc = "Delete window" })

-- Tabs
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close other tabs" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous tab" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First tab" })
map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last tab" })

-- Move lines (count-aware), reindenting afterwards
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move line up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("x", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move selection down" })
map("x", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move selection up" })

-- Keep the selection after indenting
map("x", "<", "<gv")
map("x", ">", ">gv")

-- Undo break-points: each , . ; starts a new undo step in insert mode
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- System clipboard (registers stay separate otherwise)
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Yank to EOL to system clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste system clipboard after" })
map({ "n", "x" }, "<leader>P", '"+P', { desc = "Paste system clipboard before" })

-- Buffers
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to other buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to other buffer" })
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New file" })

-- Search: <Esc> clears highlight (and stops an active snippet)
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd.nohlsearch()
  if vim.snippet.active() then
    vim.snippet.stop()
  end
  return "<esc>"
end, { expr = true, desc = "Escape and clear hlsearch" })

-- n always goes forward, N backward, regardless of / or ?; zv opens folds
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next search result" })
map({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev search result" })
map({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })

-- Quickfix / location list toggles
map("n", "<leader>xq", function()
  local open = vim.fn.getqflist({ winid = 0 }).winid ~= 0
  local ok, err = pcall(open and vim.cmd.cclose or vim.cmd.copen)
  if not ok then vim.notify(err, vim.log.levels.ERROR) end
end, { desc = "Quickfix list" })
map("n", "<leader>xl", function()
  local open = vim.fn.getloclist(0, { winid = 0 }).winid ~= 0
  local ok, err = pcall(open and vim.cmd.lclose or vim.cmd.lopen)
  if not ok then vim.notify(err, vim.log.levels.ERROR) end
end, { desc = "Location list" })

-- Diagnostics: every jump (including the built-in ]d [d) shows a float
vim.diagnostic.config({
  jump = {
    on_jump = function(diagnostic, bufnr)
      if diagnostic then
        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
      end
    end,
  },
})
local function diag_jump(count, severity)
  return function()
    vim.diagnostic.jump({ count = count * vim.v.count1, severity = vim.diagnostic.severity[severity] })
  end
end
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "]e", diag_jump(1, "ERROR"), { desc = "Next error" })
map("n", "[e", diag_jump(-1, "ERROR"), { desc = "Prev error" })
map("n", "]w", diag_jump(1, "WARN"), { desc = "Next warning" })
map("n", "[w", diag_jump(-1, "WARN"), { desc = "Prev warning" })

-- Update plugins: review pending updates in a buffer; :write applies, :quit cancels
map("n", "<leader>U", function()
  vim.pack.update()
end, { desc = "Update plugins" })

-- Misc
map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect pos" })
map("n", "<leader>uI", function()
  vim.treesitter.inspect_tree()
  vim.api.nvim_input("I")
end, { desc = "Inspect tree" })

-- Expand %% to the current buffer's directory on the command line.
-- An expr mapping, so the directory is looked up when you type it.
map("c", "%%", function()
  return vim.fn.expand("%:p:h") .. "/"
end, { expr = true, desc = "Expand directory of current buffer" })
