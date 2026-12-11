--------------------------------------------------------------------------------
-- Colourscheme: catppuccin (https://github.com/catppuccin/nvim)
--------------------------------------------------------------------------------

-- The repository is called "nvim", which would also be its directory name,
-- so give it a clearer one.
vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
})

require("catppuccin").setup({
  flavour = "mocha",
  -- Integrations (highlights for other plugins) are enabled automatically
  -- for whatever vim.pack has installed: auto_integrations defaults to true.
  lsp_styles = {
    underlines = { -- Undercurl LSP diagnostics, as LazyVim did
      errors = { "undercurl" },
      hints = { "undercurl" },
      warnings = { "undercurl" },
      information = { "undercurl" },
    },
  },
})

vim.cmd.colorscheme("catppuccin")
