--------------------------------------------------------------------------------
-- diffview-plus.nvim (https://github.com/dlyongemallo/diffview-plus.nvim)
-- A maintained fork of sindrets/diffview.nvim, which stopped in 2024. Opens a
-- tab with a file panel and side-by-side diffs for every changed file, a
-- commit history browser, and a 3-way merge tool for conflicts.
--   <Tab> / <S-Tab>   next / previous file      ]c [c   next / previous change
--   g?                all keymaps in the view    q       close (in the panels)
-- Merge tool: ]x [x step through conflicts; <leader>co / ct / cb / ca choose
-- ours / theirs / base / all for the conflict under the cursor.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/dlyongemallo/diffview-plus.nvim" })

local close = { "n", "q", "<Cmd>DiffviewClose<CR>", { desc = "Close Diffview" } }

require("diffview").setup({
  -- Deleted lines show as the ╱ fill from options.lua's fillchars, in a
  -- subtler colour, and changed lines are coloured differently on each side
  enhanced_diff_hl = true,
  -- Close the buffers Diffview opened, so they don't pile up in the bufferline
  clean_up_buffers = true,
  keymaps = {
    -- q in the panels only: the diff windows hold your real files, where q
    -- still records macros
    file_panel = { close },
    file_history_panel = { close },
  },
})

local map = vim.keymap.set
map("n", "<leader>gv", "<Cmd>DiffviewToggle<CR>", { desc = "Diffview: changes (toggle)" })
map("n", "<leader>gF", "<Cmd>DiffviewFileHistory %<CR>", { desc = "Diffview: file history" })
map("x", "<leader>gF", ":DiffviewFileHistory<CR>", { desc = "Diffview: history of selected lines" })
map("n", "<leader>gL", "<Cmd>DiffviewFileHistory<CR>", { desc = "Diffview: repo history" })
