-- Neovim config built on the native plugin manager (vim.pack).
-- Run with: NVIM_APPNAME=nvim-pack nvim

--------------------------------------------------------------------------------
-- Leaders
--------------------------------------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = ","

--------------------------------------------------------------------------------
-- Options
-- vim.opt is the Lua-friendly interface: list/map options (fillchars,
-- shortmess, path) can be set from tables and changed with :append().
--------------------------------------------------------------------------------
local opt = vim.opt

-- Editing
opt.expandtab = true -- Insert spaces instead of tabs
opt.shiftwidth = 2 -- Indent size for >>, << and autoindent
opt.tabstop = 2 -- Width of a real tab character
opt.shiftround = true -- Round >> and << to a multiple of shiftwidth
opt.smartindent = true -- Basic syntax-aware auto indent
opt.undofile = true -- Persist undo history to disk (stdpath("state")/undo)
opt.undolevels = 10000
opt.virtualedit = "block" -- Visual-block can extend past end of line
opt.formatoptions = "jcroqlnt" -- NB: many ftplugins override this per filetype
opt.textwidth = 80
opt.swapfile = false -- Always have git
opt.mouse = "" -- Mouse gets in the way
opt.confirm = true -- Ask to save instead of failing on :q with changes
opt.autowrite = true -- Save before :make, :next, etc.
vim.g.markdown_recommended_style = 0 -- Stop markdown ftplugin forcing 4-space indent

-- Search
opt.ignorecase = true -- Case-insensitive search...
opt.smartcase = true -- ...unless the pattern contains a capital
opt.grepprg = "rg --vimgrep" -- :grep uses ripgrep
opt.grepformat = "%f:%l:%c:%m"
opt.path:append("/home/scott/dev/vX/WCN/lib,/home/scott/dev/vX/WCN/t/lib") -- Help 'gf' find Perl libs

-- Movement / scrolling
opt.scrolloff = 4 -- Lines of context above/below cursor
opt.sidescrolloff = 8 -- Columns of context left/right
opt.jumpoptions = "view" -- <C-o>/<C-i> restore the view, not just the cursor
opt.smoothscroll = true -- Scroll wrapped lines by screen line

-- Appearance
opt.number = true -- I like actual line numbers...
opt.relativenumber = false -- ...not relative ones
opt.cursorline = true
opt.signcolumn = "yes" -- Always show, so text doesn't shift when signs appear
opt.list = true -- Show tabs, trailing spaces, nbsp (see :h 'listchars')
opt.wrap = true -- Wrap not horizontal scroll
opt.linebreak = true -- Wrap at word boundaries
opt.conceallevel = 2 -- Hide markup like **bold** markers
opt.laststatus = 3 -- One global statusline
opt.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ", -- Hide ~ on lines after end of buffer
}
opt.spelllang = "gd,en_gb" -- Gàidhlig and Proper English

-- Windows
opt.splitright = true -- :vsplit opens to the right
opt.splitbelow = true -- :split opens below
opt.splitkeep = "screen" -- Don't scroll text when splitting
opt.winminwidth = 5

-- Popup menu / completion
opt.pumheight = 10 -- Max items in the popup menu
opt.pumblend = 10 -- Slight popup transparency
opt.completeopt = "menu,menuone,noselect"
opt.wildmode = "longest:full,full" -- Cmdline: longest common match, then cycle

-- Messages / timing
opt.shortmess:append({ W = true, I = true, c = true, C = true })
opt.updatetime = 200 -- Faster CursorHold (and swap writes, but swap is off)
opt.timeoutlen = 300 -- Shorter wait for multi-key mappings

-- Folding (treesitter based; works for filetypes that have a parser)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldnestmax = 1
opt.foldlevel = 99 -- Open files unfolded
opt.foldtext = "" -- Closed fold shows its first line, highlighted
