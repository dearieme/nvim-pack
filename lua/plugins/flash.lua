--------------------------------------------------------------------------------
-- flash.nvim (https://github.com/folke/flash.nvim)
-- Jump with labels. Default config, as LazyVim, which also enhances
-- f / F / t / T: matches are highlighted, repeating f (or ;) goes to the next
-- one, and they work across lines.
--   s{chars}{label}    jump anywhere on screen (also as a motion: ds{..})
--   S{label}           select / operate on a treesitter node
--   r                  remote, in operator-pending: yr{chars}{label}iw yanks
--                      a word elsewhere and returns
--   R                  treesitter search, in operator-pending / visual
--   <C-s>              while typing a / search: toggle labels on matches
--   <C-space>          incremental selection: again to grow, <BS> to shrink
--                      (Neovim's built-in an/in are used by mini.ai)
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/folke/flash.nvim" })

local flash = require("flash")
flash.setup({})

local map = vim.keymap.set
map({ "n", "x", "o" }, "s", flash.jump, { desc = "Flash" })
map({ "n", "x", "o" }, "S", flash.treesitter, { desc = "Flash treesitter" })
map("o", "r", flash.remote, { desc = "Remote flash" })
map({ "o", "x" }, "R", flash.treesitter_search, { desc = "Treesitter search" })
map("c", "<C-s>", flash.toggle, { desc = "Toggle flash search" })
map({ "n", "x", "o" }, "<C-space>", function()
  flash.treesitter({ actions = { ["<C-space>"] = "next", ["<BS>"] = "prev" } })
end, { desc = "Treesitter incremental selection" })
