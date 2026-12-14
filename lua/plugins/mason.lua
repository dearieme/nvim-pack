--------------------------------------------------------------------------------
-- Mason (https://github.com/mason-org/mason.nvim)
-- Installs language servers, formatters and linters into
-- stdpath("data")/mason and puts its bin/ directory on $PATH, so
-- vim.lsp.enable() and formatters find them by name. :Mason opens the UI.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/mason-org/mason.nvim" })

require("mason").setup()

-- Mason package names (not lspconfig names) to keep installed.
local ensure_installed = {
  -- Language servers (plugins/lsp.lua)
  "bash-language-server",
  "lua-language-server",
  "marksman",
  "perlnavigator",
  "shellcheck", -- used by bash-language-server for diagnostics
  -- Formatters (plugins/conform.lua); perltidy isn't in mason: pacman perl-tidy
  "markdown-toc",
  "prettier",
  "shfmt",
  "stylua",
  -- Linters (plugins/lint.lua); perlcritic isn't in mason: pacman perl-perl-critic
  "markdownlint-cli2",
}

local registry = require("mason-registry")

-- When a server finishes installing, start it in already-open buffers by
-- re-running vim.lsp.enable()'s FileType handlers (as Neovim itself does).
registry:on("package:install:success", vim.schedule_wrap(function(pkg)
  vim.notify("mason: installed " .. pkg.name)
  vim.cmd.doautoall("nvim.lsp.enable FileType")
end))

-- Install anything missing, in the background (mason has no built-in
-- ensure_installed; this replaces LazyVim's).
registry.refresh(function()
  for _, name in ipairs(ensure_installed) do
    local ok, pkg = pcall(registry.get_package, name)
    if not ok then
      vim.notify("mason: unknown package " .. name, vim.log.levels.WARN)
    elseif not pkg:is_installed() and not pkg:is_installing() then
      pkg:install()
    end
  end
end)

vim.keymap.set("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })
