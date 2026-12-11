--------------------------------------------------------------------------------
-- Icons: mini.icons (https://github.com/nvim-mini/mini.icons)
-- File/filetype icons used by snacks (picker, explorer, dashboard) and later
-- the statusline. Needs a Nerd Font in the terminal.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/nvim-mini/mini.icons" })

require("mini.icons").setup()

-- Plugins that only know nvim-web-devicons (lualine) get mini.icons instead:
-- the first require("nvim-web-devicons") installs mini.icons' stand-in.
package.preload["nvim-web-devicons"] = function()
  require("mini.icons").mock_nvim_web_devicons()
  return package.loaded["nvim-web-devicons"]
end
