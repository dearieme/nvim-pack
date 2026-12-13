--------------------------------------------------------------------------------
-- Snacks (https://github.com/folke/snacks.nvim)
-- A collection of small modules; each is off unless enabled below. Picker,
-- explorer, bufdelete, terminal, lazygit and toggles work on demand when
-- called, so they need no `enabled`. The global `Snacks` is set up by setup().
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/folke/snacks.nvim" })

-- In a terminal split, <C-h/j/k/l> move to the neighbouring window (as in
-- normal mode); in a floating terminal they're passed through to the shell.
local function term_nav(dir)
  return function(self)
    return self:is_floating() and "<c-" .. dir .. ">" or vim.schedule(function()
      vim.cmd.wincmd(dir)
    end)
  end
end

require("snacks").setup({
  bigfile = { enabled = true }, -- Disable heavy features on huge files
  dashboard = { -- Start screen (default preset)
    enabled = true,
    -- The default sections end with "startup", which reads lazy.nvim's stats
    -- and errors without it, so list the sections without that one.
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
    },
  },
  explorer = { enabled = true }, -- Replace netrw when opening a directory
  indent = { enabled = true }, -- Indent guides
  input = { enabled = true }, -- Floating vim.ui.input (LSP rename etc.)
  notifier = { enabled = true }, -- Notification popups (vim.notify)
  picker = { -- Also used for vim.ui.select
    enabled = true,
    -- <A-t> in a picker: send its results to a trouble panel (plugins/trouble.lua)
    actions = {
      trouble_open = function(...)
        return require("trouble.sources.snacks").actions.trouble_open.action(...)
      end,
    },
    win = { input = { keys = { ["<a-t>"] = { "trouble_open", mode = { "n", "i" } } } } },
  },
  scope = { enabled = true }, -- Scope highlight; ii/ai textobjects, [i ]i jumps
  scroll = { enabled = true }, -- Smooth scrolling
  statuscolumn = { enabled = true }, -- Gutter: marks/signs | number | git/fold
  words = { enabled = true }, -- Highlight LSP references under cursor
  terminal = {
    win = {
      keys = {
        nav_h = { "<C-h>", term_nav("h"), desc = "Go to left window", expr = true, mode = "t" },
        nav_j = { "<C-j>", term_nav("j"), desc = "Go to lower window", expr = true, mode = "t" },
        nav_k = { "<C-k>", term_nav("k"), desc = "Go to upper window", expr = true, mode = "t" },
        nav_l = { "<C-l>", term_nav("l"), desc = "Go to right window", expr = true, mode = "t" },
        hide_slash = { "<C-/>", "hide", desc = "Hide terminal", mode = "t" },
        hide_underscore = { "<c-_>", "hide", desc = "Hide terminal", mode = "t" }, -- <C-/> in some terminals
      },
    },
  },
})

--------------------------------------------------------------------------------
-- Keymaps
--------------------------------------------------------------------------------
local map = vim.keymap.set

-- "Root" = git root of the current file, else the cwd
local function root()
  return vim.fs.root(0, ".git") or vim.uv.cwd()
end

-- Picker shorthand: pick("files") returns a function running Snacks.picker.files
-- in the root dir; extra opts override that.
local function pick(source, opts)
  return function()
    Snacks.picker[source](vim.tbl_extend("force", { cwd = root() }, opts or {}))
  end
end

-- Find / grep
map("n", "<leader><space>", pick("files"), { desc = "Find files (root)" })
map("n", "<leader>ff", pick("files"), { desc = "Find files (root)" })
map("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "Recent files" })
map("n", "<leader>fc", pick("files", { cwd = vim.fn.stdpath("config") }), { desc = "Find config file" })
map("n", "<leader>,", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", "<leader>/", pick("grep"), { desc = "Grep (root)" })
map("n", "<leader>sg", pick("grep"), { desc = "Grep (root)" })
map({ "n", "x" }, "<leader>sw", pick("grep_word"), { desc = "Grep word/selection (root)" })

-- Work repo: Perl modules only. TODO: revisit (filter by extension instead?)
map("n", "<leader>fl", pick("files", { cwd = "./WCN/lib" }), { desc = "Find files (./WCN/lib)" })
map("n", "<leader>sl", pick("grep", { cwd = "./WCN/lib" }), { desc = "Grep (./WCN/lib)" })

-- Vim lookups
map("n", "<leader>sh", function() Snacks.picker.help() end, { desc = "Help pages" })
map("n", "<leader>sk", function() Snacks.picker.keymaps() end, { desc = "Keymaps" })
map("n", "<leader>sc", function() Snacks.picker.command_history() end, { desc = "Command history" })
map("n", "<leader>:", function() Snacks.picker.command_history() end, { desc = "Command history" })
map("n", "<leader>sR", function() Snacks.picker.resume() end, { desc = "Resume last picker" })
map("n", "<leader>sj", function() Snacks.picker.jumps() end, { desc = "Jumps" })
map("n", "<leader>sm", function() Snacks.picker.marks() end, { desc = "Marks" })
map("n", "<leader>su", function() Snacks.picker.undo() end, { desc = "Undo tree" })
map("n", "<leader>sb", function() Snacks.picker.lines() end, { desc = "Buffer lines" })

-- Lists
map("n", "<leader>sd", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
map("n", "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, { desc = "Buffer diagnostics" })
map("n", "<leader>sq", function() Snacks.picker.qflist() end, { desc = "Quickfix list" })

-- Git
map("n", "<leader>gs", function() Snacks.picker.git_status() end, { desc = "Git status" })
map("n", "<leader>gd", function() Snacks.picker.git_diff() end, { desc = "Git diff (hunks)" })
map("n", "<leader>gl", pick("git_log"), { desc = "Git log" })
map("n", "<leader>gf", function() Snacks.picker.git_log_file() end, { desc = "Git file history" })
map("n", "<leader>gb", function() Snacks.picker.git_log_line() end, { desc = "Git blame line" })
map("n", "<leader>gg", function() Snacks.lazygit({ cwd = root() }) end, { desc = "Lazygit (root)" })

-- Explorer
map("n", "<leader>e", function() Snacks.explorer({ cwd = root() }) end, { desc = "Explorer (root)" })
map("n", "<leader>E", function() Snacks.explorer() end, { desc = "Explorer (cwd)" })

-- Notifications
map("n", "<leader>n", function() Snacks.picker.notifications() end, { desc = "Notification history" })
map("n", "<leader>un", function() Snacks.notifier.hide() end, { desc = "Dismiss notifications" })

-- Buffers: delete without closing the window
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete buffer" })
map("n", "<leader>bo", function() Snacks.bufdelete.other() end, { desc = "Delete other buffers" })

-- Terminal (<C-_> is what many terminals send for <C-/>)
map({ "n", "t" }, "<C-/>", function() Snacks.terminal.focus(nil, { cwd = root() }) end, { desc = "Terminal (root)" })
map({ "n", "t" }, "<C-_>", function() Snacks.terminal.focus(nil, { cwd = root() }) end, { desc = "Terminal (root)" })

-- LSP references (words): jump between highlighted references
map("n", "]]", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next reference" })
map("n", "[[", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Prev reference" })

-- Toggles: each shows a notification with the new state
-- 'autocomplete' is global-local: a buffer has no local value (nil) until one
-- is set, so fall back to the global value rather than use toggle.option().
Snacks.toggle.new({
  id = "autocomplete",
  name = "Autocomplete (buffer)",
  get = function()
    local value = vim.bo.autocomplete
    if value == nil then
      return vim.go.autocomplete
    end
    return value
  end,
  set = function(state)
    vim.bo.autocomplete = state
  end,
}):map("<leader>bc")
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("relativenumber", { name = "Relative number" }):map("<leader>uL")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle.option("conceallevel", { off = 0, on = 2, name = "Conceal level" }):map("<leader>uc")
Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark background" }):map("<leader>ub")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.scroll():map("<leader>uS")
Snacks.toggle.dim():map("<leader>uD")
Snacks.toggle.zen():map("<leader>uz")
Snacks.toggle.zoom():map("<leader>wm")
