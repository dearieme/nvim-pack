-- Neovim config built on the native plugin manager (vim.pack).
-- Run with: NVIM_APPNAME=nvim-pack nvim

--------------------------------------------------------------------------------
-- Leaders
--------------------------------------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Order matters: leaders above must be set before keymaps are created,
-- since <leader> is expanded when a mapping is defined.
-- require("config.x") loads lua/config/x.lua from the runtimepath.
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.completion")

-- Plugins: each file calls vim.pack.add() (installing on first run) and then
-- configures the plugin. Colourscheme first so everything after it uses it.
require("plugins.colorscheme")
require("plugins.treesitter")
require("plugins.textobjects")
require("plugins.mini-ai")
require("plugins.mini-surround")
require("plugins.flash")
require("plugins.icons")
require("plugins.snacks")
require("plugins.gitsigns")
if not vim.g.started_by_firenvim then -- no statusline in the browser
  require("plugins.lualine")
end
require("plugins.bufferline")
require("plugins.mini-pairs") -- after snacks: uses Snacks.toggle
require("plugins.mason") -- before lsp: puts mason's bin/ on $PATH
require("plugins.lsp")
require("plugins.lazydev")
require("plugins.conform")
require("plugins.lint")
require("plugins.trouble")
require("plugins.todo-comments")
require("plugins.markdown")
require("plugins.firenvim")
require("plugins.snippets")
require("plugins.which-key") -- last: describes keymaps from everything above
