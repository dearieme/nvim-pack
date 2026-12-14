--------------------------------------------------------------------------------
-- Markdown
--   render-markdown.nvim: renders headings, code blocks, lists, checkboxes and
--     tables in the buffer (raw text shows on the cursor line). <leader>um toggles.
--   markdown-preview.nvim: live preview in the browser. <leader>cp toggles.
-- (Formatting/linting for markdown are in conform.lua / lint.lua; the LSP is
-- marksman.)
--------------------------------------------------------------------------------

-- markdown-preview needs a prebuilt helper app downloaded after install and
-- on update (lazy.nvim's `build`). Registered before vim.pack.add so it also
-- catches the first install. The synchronous install waits for the download:
-- the default one runs in a background terminal, and quitting Neovim before
-- it finishes leaves a truncated binary.
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("my_markdown", { clear = true }),
  callback = function(ev)
    local data = ev.data
    if data.spec.name == "markdown-preview.nvim" and data.kind ~= "delete" then
      if not data.active then
        vim.cmd.packadd("markdown-preview.nvim")
      end
      vim.fn["mkdp#util#install_sync"](true) -- true: silent
    end
  end,
})

vim.pack.add({
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/iamcco/markdown-preview.nvim",
})

local render = require("render-markdown")

render.setup({
  code = {
    sign = false, -- no language icon in the sign column
    width = "block", -- background only as wide as the code, not the window
    right_pad = 1,
  },
  heading = {
    sign = true, -- heading level icon in the sign column
  },
  checkbox = {
    enabled = true,
  },
})

Snacks.toggle({
  name = "Render Markdown",
  get = render.get,
  set = render.set,
}):map("<leader>um")

vim.api.nvim_create_autocmd("FileType", {
  group = "my_markdown",
  pattern = "markdown",
  callback = function(ev)
    vim.keymap.set("n", "<leader>cp", "<Cmd>MarkdownPreviewToggle<CR>", { buffer = ev.buf, desc = "Markdown preview" })
  end,
})
