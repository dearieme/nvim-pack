--------------------------------------------------------------------------------
-- Buffer tabs: bufferline.nvim (https://github.com/akinsho/bufferline.nvim)
-- Open buffers along the top, with file icons and LSP diagnostic counts.
--   [b ]b   previous/next buffer in the bar's order (replacing Neovim's
--           :bprevious/:bnext, which use buffer numbers)
-- Close buffers with <leader>bd / <leader>bo (snacks.lua).
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/akinsho/bufferline.nvim" })

require("bufferline").setup({
  highlights = require("catppuccin.special.bufferline").get_theme(),
  options = {
    -- Close via Snacks so the window layout is kept
    close_command = function(n)
      Snacks.bufdelete(n)
    end,
    right_mouse_command = function(n)
      Snacks.bufdelete(n)
    end,
    always_show_bufferline = true,
    diagnostics = "nvim_lsp",
    diagnostics_indicator = function(_, _, diag)
      local ret = (diag.error and " " .. diag.error .. " " or "")
        .. (diag.warning and " " .. diag.warning or "")
      return vim.trim(ret)
    end,
    -- Keep the bar clear of the snacks explorer sidebar
    offsets = { { filetype = "snacks_layout_box" } },
  },
})

vim.keymap.set("n", "[b", "<Cmd>BufferLineCyclePrev<CR>", { desc = "Prev buffer" })
vim.keymap.set("n", "]b", "<Cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })
