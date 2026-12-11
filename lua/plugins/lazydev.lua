--------------------------------------------------------------------------------
-- lazydev (https://github.com/folke/lazydev.nvim)
-- Makes lua_ls aware of the Neovim API and of plugins when editing Lua in
-- this config, loading only the libraries a file actually require()s.
-- (Works with vim.pack: it finds plugins under pack/*/opt.)
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/folke/lazydev.nvim" })

require("lazydev").setup({
  library = {
    -- Load these when the word appears in the file, even without require()
    { path = "${3rd}/luv/library", words = { "vim%.uv" } },
    { path = "snacks.nvim", words = { "Snacks" } },
  },
})
