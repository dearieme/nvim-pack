--------------------------------------------------------------------------------
-- Completion: Neovim's built-in insert and command-line completion
--
-- Insert mode: 'autocomplete' opens the popup menu as you type, collecting
-- items from the sources in 'complete'. The "o" source is 'omnifunc', which
-- Neovim sets to vim.lsp.omnifunc() when a server attaches, so LSP items
-- (and snippets, via mini.snippets' LSP server) share the menu with words
-- from buffers. LspAttach (plugins/lsp.lua) calls vim.lsp.completion.enable()
-- so accepting an item applies its LSP extras (snippet expansion, imports).
--
-- Keys:  <Tab>/<S-Tab> next/prev item (supertab, below; <C-n>/<C-p> also)
--   <C-y> accept   <C-e> cancel   <C-x><C-f> file paths   <C-x><C-o> LSP only
--   Inside a snippet <Tab>/<S-Tab> jump between fields instead
-- <leader>bc toggles autocomplete for the buffer (plugins/snacks.lua).
--------------------------------------------------------------------------------
local o = vim.o

o.autocomplete = true

-- Not in snacks' input boxes (picker search, rename prompts): words from other
-- buffers are no use there, and while the menu is open Neovim reports typing as
-- TextChangedP instead of TextChangedI, so the picker stops filtering.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("my_no_autocomplete", { clear = true }),
  pattern = { "snacks_picker_input", "snacks_input" },
  callback = function(ev)
    vim.bo[ev.buf].autocomplete = false
  end,
})
o.complete = "o,.,w,b,u" -- LSP, this buffer, visible windows, listed, unloaded
o.completeopt = "menu,menuone,noselect,popup" -- popup: docs for selected item

-- <CR> always means newline: if the menu is open, close it first (keeping
-- what's typed), so <CR> never accepts an item. Accept with <C-y>.
-- mini.pairs' cr() (plugins/mini-pairs.lua) turns {|} + <CR> into a block;
-- mini.pairs won't map <CR> itself because this mapping exists.
vim.keymap.set("i", "<CR>", function()
  local mini_pairs = package.loaded["mini.pairs"] -- nil until it's set up
  local newline = mini_pairs and mini_pairs.cr() or "<CR>"
  return vim.fn.pumvisible() == 1 and "<C-e>" .. newline or newline
end, { expr = true, desc = "Newline (never accept completion)" })

-- Supertab. In order:
--   1. a snippet has a field in that direction: jump to it (closing the menu
--      first if open; use <C-n>/<C-p> to pick from the menu inside snippets)
--   2. the menu is open: next/prev item
--   3. otherwise: a real <Tab>/<S-Tab>
-- Replaces Neovim's default <Tab>/<S-Tab> maps, which only do step 1.
local function supertab(direction, key, menu_key)
  return function()
    local menu = vim.fn.pumvisible() == 1
    if vim.snippet.active({ direction = direction }) then
      return (menu and "<C-e>" or "") .. ("<Cmd>lua vim.snippet.jump(%d)<CR>"):format(direction)
    elseif menu then
      return menu_key
    end
    return key
  end
end
vim.keymap.set({ "i", "s" }, "<Tab>", supertab(1, "<Tab>", "<C-n>"), { expr = true, desc = "Next item / snippet field" })
vim.keymap.set({ "i", "s" }, "<S-Tab>", supertab(-1, "<S-Tab>", "<C-p>"), { expr = true, desc = "Prev item / snippet field" })

--------------------------------------------------------------------------------
-- Command line: open the wildmenu popup as you type :commands and /searches
--------------------------------------------------------------------------------
o.wildmode = "noselect:lastused,full" -- Show menu without selecting; <Tab> cycles
o.wildoptions = "pum" -- As a popup menu

vim.api.nvim_create_autocmd("CmdlineChanged", {
  group = vim.api.nvim_create_augroup("my_cmdline_autocomplete", { clear = true }),
  pattern = { ":", "/", "?" },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

-- <Tab>/<S-Tab> move through the menu. History keys always mean history,
-- even while the menu is showing: <C-e> closes the menu first. <C-p>/<C-n>
-- behave like <Up>/<Down> (recall commands starting with what's typed).
local function history(key)
  return function()
    return (vim.fn.wildmenumode() == 1 and "<C-e>" or "") .. key
  end
end
vim.keymap.set("c", "<C-p>", history("<Up>"), { expr = true, desc = "Older matching command" })
vim.keymap.set("c", "<C-n>", history("<Down>"), { expr = true, desc = "Newer matching command" })
vim.keymap.set("c", "<Up>", history("<Up>"), { expr = true, desc = "Older matching command" })
vim.keymap.set("c", "<Down>", history("<Down>"), { expr = true, desc = "Newer matching command" })
