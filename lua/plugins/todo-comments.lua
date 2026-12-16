--------------------------------------------------------------------------------
-- todo-comments.nvim (https://github.com/folke/todo-comments.nvim)
-- Highlights TODO, FIX(ME), HACK, WARN, PERF, NOTE and TEST in comments
-- (keyword followed by a colon, e.g. "TODO: ...").
--------------------------------------------------------------------------------

vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim", -- needed by its search (<leader>xt/xT)
  "https://github.com/folke/todo-comments.nvim",
})

local todo = require("todo-comments")

todo.setup({})

local map = vim.keymap.set
map("n", "]t", todo.jump_next, { desc = "Next todo comment" })
map("n", "[t", todo.jump_prev, { desc = "Previous todo comment" })
map("n", "<leader>st", function() Snacks.picker("todo_comments") end, { desc = "Todo" })
map("n", "<leader>sT", function()
  Snacks.picker("todo_comments", { keywords = { "TODO", "FIX", "FIXME" } })
end, { desc = "Todo/Fix/Fixme" })
map("n", "<leader>xt", "<Cmd>Trouble todo toggle<CR>", { desc = "Todo (Trouble)" })
map("n", "<leader>xT", "<Cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<CR>", { desc = "Todo/Fix/Fixme (Trouble)" })
