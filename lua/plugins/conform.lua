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
    -- toc first, so prettier tidies the list it writes
    markdown = { "toc", "prettier", "markdownlint-cli2" },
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
    -- Table of contents between <!-- toc --> and <!-- tocstop -->, in files
    -- that have the marker (config/markdown_toc.lua)
    toc = {
      condition = function(_, ctx)
        return require("config.markdown_toc").has_marker(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false))
      end,
      format = function(_, ctx, lines, callback)
        local indent = vim.bo[ctx.buf].expandtab and (" "):rep(ctx.shiftwidth) or "\t"
        callback(nil, require("config.markdown_toc").update(lines, indent))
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
