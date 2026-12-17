--------------------------------------------------------------------------------
-- Options
-- vim.o takes plain values, and lua_ls knows each option's type. vim.opt is
-- used only where its table form helps (fillchars, shortmess:append()).
--------------------------------------------------------------------------------
local o = vim.o

-- Editing
o.expandtab = true -- Insert spaces instead of tabs
o.shiftwidth = 2 -- Indent size for >>, << and autoindent
o.tabstop = 2 -- Width of a real tab character
o.shiftround = true -- Round >> and << to a multiple of shiftwidth
o.smartindent = true -- Basic syntax-aware auto indent
o.undofile = true -- Persist undo history to disk (stdpath("state")/undo)
o.undolevels = 10000
o.virtualedit = "block" -- Visual-block can extend past end of line
o.formatoptions = "jcroqlnt" -- NB: many ftplugins override this per filetype
o.textwidth = 80
o.swapfile = false -- Always have git
o.mouse = "" -- Mouse gets in the way
o.confirm = true -- Ask to save instead of failing on :q with changes
o.autowrite = true -- Save before :make, :next, etc.
vim.g.markdown_recommended_style = 0 -- Stop markdown ftplugin forcing 4-space indent

-- Search
o.ignorecase = true -- Case-insensitive search...
o.smartcase = true -- ...unless the pattern contains a capital
o.grepprg = "rg --vimgrep" -- :grep uses ripgrep
o.grepformat = "%f:%l:%c:%m"

-- Movement / scrolling
o.scrolloff = 4 -- Lines of context above/below cursor
o.sidescrolloff = 8 -- Columns of context left/right
o.jumpoptions = "view" -- <C-o>/<C-i> restore the view, not just the cursor
o.smoothscroll = true -- Scroll wrapped lines by screen line

-- Appearance
o.guifont = "Maple Mono NF:h15" -- GUIs only (firenvim); terminals use their own font
o.number = true -- I like actual line numbers...
o.relativenumber = false -- ...not relative ones
o.cursorline = true
o.signcolumn = "yes" -- Always show, so text doesn't shift when signs appear
o.list = true -- Show tabs, trailing spaces, nbsp (see :h 'listchars')
o.wrap = true -- Wrap not horizontal scroll
o.linebreak = true -- Wrap at word boundaries
o.conceallevel = 2 -- Hide markup like **bold** markers
o.laststatus = 3 -- One global statusline
vim.opt.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ", -- Hide ~ on lines after end of buffer
}
o.spelllang = "gd,en_gb" -- Gàidhlig and Proper English

-- Windows
o.splitright = true -- :vsplit opens to the right
o.splitbelow = true -- :split opens below
o.splitkeep = "screen" -- Don't scroll text when splitting
o.winminwidth = 5

-- Popup menu (completion settings are in config/completion.lua)
o.pumheight = 10 -- Max items in the popup menu
o.pumblend = 10 -- Slight popup transparency

-- Messages / timing
-- W: no "written" message; c, C: no completion-menu messages. ('I' is left out
-- so Neovim's intro screen shows when starting without a file.)
vim.opt.shortmess:append("WcC")
o.updatetime = 200 -- Faster CursorHold (and swap writes, but swap is off)
o.timeoutlen = 300 -- Short wait for multi-key mappings; which-key shows the options

-- Folding (treesitter based; works for filetypes that have a parser)
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldnestmax = 1
o.foldlevel = 99 -- Open files unfolded
o.foldtext = "" -- Closed fold shows its first line, highlighted
