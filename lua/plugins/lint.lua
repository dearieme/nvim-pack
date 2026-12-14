--------------------------------------------------------------------------------
-- Linting: nvim-lint (https://github.com/mfussenegger/nvim-lint)
-- Runs command-line linters and shows their output as diagnostics, for
-- filetypes whose language server doesn't cover it. (Shell is covered by
-- bashls, which runs shellcheck.)
-- <leader>uP toggles perlcritic.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/mfussenegger/nvim-lint" })

local lint = require("lint")

lint.linters_by_ft = {
  markdown = { "markdownlint-cli2" },
  perl = { "perlcritic" }, -- needs Perl::Critic (pacman: perl-perl-critic); reads ~/.perlcriticrc
}

vim.g.perlcritic_enabled = true

-- Run the filetype's linters, skipping any that aren't installed (rather than
-- erroring) and perlcritic when toggled off
local function try_lint()
  local names = vim.tbl_filter(function(name)
    if name == "perlcritic" and not vim.g.perlcritic_enabled then
      return false
    end
    local linter = lint.linters[name]
    if type(linter) == "function" then -- some linters are built by a function
      linter = linter()
    end
    local cmd = linter and linter.cmd
    if type(cmd) == "function" then
      cmd = cmd()
    end
    return cmd ~= nil and vim.fn.executable(cmd) == 1
  end, lint.linters_by_ft[vim.bo.filetype] or {})
  for _, name in ipairs(names) do
    -- markdownlint-cli2 must run where its config is (config/markdownlint.lua)
    local cwd = name == "markdownlint-cli2" and require("config.markdownlint")(0) or nil
    lint.try_lint(name, { cwd = cwd })
  end
end

-- FileType rather than BufReadPost: the filetype isn't known yet at BufReadPost
vim.api.nvim_create_autocmd({ "FileType", "BufWritePost", "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("my_lint", { clear = true }),
  callback = try_lint,
})

Snacks.toggle({
  name = "Perlcritic",
  get = function()
    return vim.g.perlcritic_enabled
  end,
  set = function(state)
    vim.g.perlcritic_enabled = state
    if state then
      try_lint()
    else
      vim.diagnostic.reset(lint.get_namespace("perlcritic"))
    end
  end,
}):map("<leader>uP")
