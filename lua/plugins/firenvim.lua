--------------------------------------------------------------------------------
-- Firenvim (https://github.com/glacambre/firenvim): Neovim in browser textareas.
-- Never takes over automatically; activate it with the browser shortcut
-- (Firefox: Manage Extension Shortcuts, set to <C-6> because GitHub's
-- markdown editor already uses the default <C-e>).
--
-- The browser starts Neovim via ~/.local/share/firenvim/firenvim, written by
-- firenvim#install(): it records NVIM_APPNAME, so whichever config installed
-- last is the one the browser uses. Installing from here (and again on each
-- update) makes that this config. To go back: :call firenvim#install(0) there.
--------------------------------------------------------------------------------

vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("my_firenvim", { clear = true }),
  callback = function(ev)
    local data = ev.data
    if data.spec.name == "firenvim" and data.kind ~= "delete" then
      if not data.active then
        vim.cmd.packadd("firenvim")
      end
      vim.fn["firenvim#install"](0)
    end
  end,
})

vim.pack.add({ "https://github.com/glacambre/firenvim" })

vim.g.firenvim_config = {
  localSettings = {
    [".*"] = {
      takeover = "never", -- security: only when activated by the shortcut
      cmdline = "neovim",
    },
  },
}

if vim.g.started_by_firenvim then -- set by the browser launcher
  vim.o.guifont = "Maple Mono NF:h11"
end
