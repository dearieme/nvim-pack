--------------------------------------------------------------------------------
-- Formatting: conform.nvim (https://github.com/stevearc/conform.nvim)
-- On demand only (no format-on-save): <leader>cf formats the buffer or the
-- visual selection. Filetypes without a formatter below use the LSP's.
-- :ConformInfo shows which formatters apply and whether they're installed.
-- gq is left as Vim's own text wrapping (no formatexpr).
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

local conform = require("conform")

conform.setup({
  default_format_opts = {
    timeout_ms = 5000,
    lsp_format = "fallback", -- no formatter configured: ask the LSP
  },
  formatters_by_ft = {
    lua = { "stylua" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    perl = { "perltidy" }, -- needs Perl::Tidy (pacman: perl-tidy); reads .perltidyrc
    -- markdown-toc first, so prettier turns its * sub-bullets into -
    markdown = { "markdown-toc", "prettier", "markdownlint-cli2" },
  },
  formatters = {
    -- Re-wrap markdown prose to 100 columns (matching ~/.markdownlint-cli2.yaml).
    -- Only markdown uses prettier; these flags override a project's .prettierrc.
    prettier = {
      prepend_args = { "--prose-wrap", "always", "--print-width", "100" },
    },
    -- Only fix markdown when markdownlint has actually reported something
    ["markdownlint-cli2"] = {
      -- Run where its config is, as the linter does (config/markdownlint.lua)
      cwd = function(_, ctx)
        return require("config.markdownlint")(ctx.buf)
      end,
      condition = function(_, ctx)
        return #vim.diagnostic.get(ctx.buf, { namespace = require("lint").get_namespace("markdownlint-cli2") }) > 0
      end,
    },
    -- Only regenerate a table of contents where a <!-- toc --> marker exists
    ["markdown-toc"] = {
      condition = function(_, ctx)
        for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
          if line:find("<!%-%- toc %-%->") then
            return true
          end
        end
        return false
      end,
    },
    injected = { options = { ignore_errors = true } },
  },
})

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  conform.format()
end, { desc = "Format" })
vim.keymap.set({ "n", "x" }, "<leader>cF", function()
  conform.format({ formatters = { "injected" } })
end, { desc = "Format injected languages" })
