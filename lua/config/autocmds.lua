--------------------------------------------------------------------------------
-- Autocmds
-- Each group is created with clear = true so re-sourcing this file doesn't
-- register duplicate autocmds.
--------------------------------------------------------------------------------
local function augroup(name)
  return vim.api.nvim_create_augroup("my_" .. name, { clear = true })
end
local autocmd = vim.api.nvim_create_autocmd

-- Reload files changed outside Neovim
autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd.checktime()
    end
  end,
})

-- Briefly highlight yanked text
autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Rebalance splits in every tab when the terminal is resized
autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Reopen files at the last cursor position
autocmd("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "gitcommit" or vim.b[ev.buf].last_loc_done then
      return
    end
    vim.b[ev.buf].last_loc_done = true
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close helper windows with q
autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = { "help", "qf", "checkhealth", "man", "nvim-pack", "gitsigns-blame", "grug-far" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set("n", "q", function()
        vim.cmd.close()
        pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
      end, { buffer = ev.buf, silent = true, desc = "Quit buffer" })
    end)
  end,
})

-- Spell check prose
autocmd("FileType", {
  group = augroup("prose_spell"),
  pattern = { "text", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Markdown: a fold per heading at every depth (# to ######), not just the top
-- level that options.lua's foldnestmax = 1 allows elsewhere
autocmd("FileType", {
  group = augroup("markdown_folds"),
  pattern = "markdown",
  callback = function()
    vim.opt_local.foldnestmax = 6
  end,
})

-- Don't hide quotes in JSON
autocmd("FileType", {
  group = augroup("json_conceal"),
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Create missing parent directories when saving (skip URLs like scp://)
autocmd("BufWritePre", {
  group = augroup("auto_create_dir"),
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(ev.match) or ev.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- gf: in a repo with WCN/, also look in its WCN/lib and WCN/t/lib (found from
-- the file's git root, so it works wherever the repo is checked out). Perl's
-- ftplugin adds perl's @INC and turns Foo::Bar into Foo/Bar.pm.
autocmd("FileType", {
  group = augroup("wcn_path"),
  callback = function(ev)
    local root = vim.fs.root(ev.buf, ".git")
    if not root or vim.fn.isdirectory(root .. "/WCN/lib") == 0 then
      return
    end
    local extra = root .. "/WCN/lib," .. root .. "/WCN/t/lib"
    local path = vim.bo[ev.buf].path
    if path == "" then
      path = vim.go.path
    end
    if not path:find(extra, 1, true) then
      vim.bo[ev.buf].path = path .. "," .. extra
    end
  end,
})
