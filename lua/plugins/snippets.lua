--------------------------------------------------------------------------------
-- Snippets: mini.snippets (https://github.com/nvim-mini/mini.snippets)
--   + friendly-snippets (https://github.com/rafamadriz/friendly-snippets)
--
-- mini.snippets loads friendly-snippets' collection and serves it from a tiny
-- in-process LSP server, so snippets appear in the normal completion menu
-- (via the "o" source in 'complete'). Accepting one with <C-y> expands it
-- with Neovim's built-in vim.snippet: <Tab>/<S-Tab> jump between fields,
-- <Esc> ends the snippet.
--------------------------------------------------------------------------------

vim.pack.add({
  "https://github.com/rafamadriz/friendly-snippets",
  "https://github.com/nvim-mini/mini.snippets",
})

local snippets = require("mini.snippets")
snippets.setup({
  -- Load snippets/<lang>.json etc. from the runtimepath, which includes
  -- friendly-snippets (and ~/.config/nvim-pack/snippets/ for my own)
  snippets = { snippets.gen_loader.from_lang() },
  -- Only use snippets through completion: no separate mini.snippets session
  -- keys, so vim.snippet is the only snippet system to learn.
  mappings = { expand = "", jump_next = "", jump_prev = "", stop = "" },
})

-- match = false: hand all snippets for the filetype to the completion menu
-- and let it do the matching
snippets.start_lsp_server({ match = false })
