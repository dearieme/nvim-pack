--------------------------------------------------------------------------------
-- trouble.nvim (https://github.com/folke/trouble.nvim)
-- Panels listing diagnostics, symbols, LSP locations, quickfix/loclist and
-- todos; <CR> jumps, q closes. A snacks picker's results go to one with <A-t>.
--   ]q [q   step through trouble's items when it's open, else :cnext/:cprev
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/folke/trouble.nvim" })

local trouble = require("trouble")

trouble.setup({
  modes = {
    lsp = { win = { position = "right" } },
  },
})

local map = vim.keymap.set
map("n", "<leader>xx", "<Cmd>Trouble diagnostics toggle<CR>", { desc = "Diagnostics (Trouble)" })
map("n", "<leader>xX", "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>", { desc = "Buffer diagnostics (Trouble)" })
map("n", "<leader>cs", "<Cmd>Trouble symbols toggle<CR>", { desc = "Symbols (Trouble)" })
map("n", "<leader>cS", "<Cmd>Trouble lsp toggle<CR>", { desc = "LSP references/definitions/... (Trouble)" })
map("n", "<leader>xL", "<Cmd>Trouble loclist toggle<CR>", { desc = "Location list (Trouble)" })
map("n", "<leader>xQ", "<Cmd>Trouble qflist toggle<CR>", { desc = "Quickfix list (Trouble)" })

local function step(dir, fallback)
  return function()
    if trouble.is_open() then
      trouble[dir]({ skip_groups = true, jump = true })
    else
      local ok, err = pcall(vim.cmd[fallback])
      if not ok then
        vim.notify(err, vim.log.levels.ERROR)
      end
    end
  end
end
map("n", "[q", step("prev", "cprev"), { desc = "Previous trouble/quickfix item" })
map("n", "]q", step("next", "cnext"), { desc = "Next trouble/quickfix item" })
