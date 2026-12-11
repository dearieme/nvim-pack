--------------------------------------------------------------------------------
-- Git signs: gitsigns.nvim (https://github.com/lewis6991/gitsigns.nvim)
-- Change markers in the gutter (shown right of the line numbers by the snacks
-- statuscolumn), hunk navigation, staging, preview and blame.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

local gs = require("gitsigns")

-- Hunk navigation covers staged hunks too (target = "all"); in diff mode
-- ]h / [h fall back to Vim's ]c / [c (next/prev change).
local function nav(direction, diff_key)
  return function()
    if diff_key and vim.wo.diff then
      vim.cmd.normal({ diff_key, bang = true })
    else
      gs.nav_hunk(direction, { target = "all" })
    end
  end
end

gs.setup({
  -- Thin bars as in LazyVim; staged changes use the same shapes with
  -- dimmer highlights
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },
  signs_staged = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
  },
  -- Keymaps only in buffers gitsigns attaches to (files in a git repo)
  on_attach = function(buf)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc, silent = true })
    end

    -- Navigation
    map("n", "]h", nav("next", "]c"), "Next hunk")
    map("n", "[h", nav("prev", "[c"), "Prev hunk")
    map("n", "]H", nav("last"), "Last hunk")
    map("n", "[H", nav("first"), "First hunk")

    -- Stage / reset (on a staged hunk, stage_hunk unstages it)
    map({ "n", "x" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage/unstage hunk")
    map({ "n", "x" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset hunk")
    map("n", "<leader>ghS", gs.stage_buffer, "Stage buffer")
    map("n", "<leader>ghR", gs.reset_buffer, "Reset buffer")

    -- Inspect
    map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview hunk inline")
    map("n", "<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame line")
    map("n", "<leader>ghB", function() gs.blame() end, "Blame buffer")
    map("n", "<leader>ghd", gs.diffthis, "Diff against index")
    map("n", "<leader>ghD", function() gs.diffthis("~") end, "Diff against HEAD~")

    -- Text object: vih, dih, yih ...
    map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select hunk")
  end,
})

-- Inline blame for the cursor line: off by default
Snacks.toggle.new({
  id = "git_line_blame",
  name = "Git line blame",
  get = function()
    return require("gitsigns.config").config.current_line_blame
  end,
  set = function(state)
    gs.toggle_current_line_blame(state)
  end,
}):map("<leader>uB")

-- The snacks statuscolumn only repaints on a redraw, and gitsigns places its
-- signs asynchronously after a file opens, so they wouldn't show until the
-- first keypress. Repaint the buffer's statuscolumn after each gitsigns
-- update, once snacks' 50ms sign cache has expired.
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("my_gitsigns_redraw", { clear = true }),
  pattern = "GitSignsUpdate",
  callback = function(ev)
    local buf = ev.data and (ev.data.buffer or ev.data.bufnr)
    vim.defer_fn(function()
      if buf and vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim__redraw({ buf = buf, statuscolumn = true })
      end
    end, 60)
  end,
})
