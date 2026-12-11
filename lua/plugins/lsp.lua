--------------------------------------------------------------------------------
-- LSP: Neovim's built-in client (vim.lsp.config / vim.lsp.enable)
--
-- nvim-lspconfig (https://github.com/neovim/nvim-lspconfig) is only a
-- collection of default server configs (lsp/<name>.lua: cmd, filetypes,
-- root markers). vim.lsp.config() below merges my settings on top, and
-- vim.lsp.enable() starts each server for its filetypes.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/neovim/nvim-lspconfig" })

-- Per-server settings (merged over nvim-lspconfig's defaults)
vim.lsp.config("perlnavigator", {
  settings = {
    perlnavigator = {
      includePaths = { "/home/scott/dev/vX/WCN/lib", "/home/scott/dev/vX/WCN/t/lib" },
      perlcriticEnabled = false,
      perlParams = { "-T" },
    },
  },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { unicodeName = true },
      workspace = { checkThirdParty = false },
      completion = { callSnippet = "Replace" },
      doc = { privateName = { "^_" } },
      hint = { -- inlay hints, as LazyVim
        enable = true,
        setType = false,
        paramType = true,
        paramName = "Disable",
        semicolon = "Disable",
        arrayIndex = "Disable",
      },
    },
  },
})

vim.lsp.enable({ "bashls", "lua_ls", "marksman", "perlnavigator" })

--------------------------------------------------------------------------------
-- Diagnostics display (as LazyVim). Jump behaviour is in config/keymaps.lua.
--------------------------------------------------------------------------------
local sev = vim.diagnostic.severity
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
  signs = {
    text = {
      [sev.ERROR] = " ",
      [sev.WARN] = " ",
      [sev.HINT] = " ",
      [sev.INFO] = " ",
    },
  },
})

--------------------------------------------------------------------------------
-- On attach: buffer-local keymaps (only for features the server supports)
-- and inlay hints. Built-in defaults also apply: K hover, grn rename, gra
-- code action, grr references, gri implementation, grt type definition,
-- gO document symbols, <C-s> signature help (insert).
--------------------------------------------------------------------------------
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my_lsp_attach", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    -- map(mode, lhs, rhs, desc, method): skipped if the server lacks `method`
    local function map(mode, lhs, rhs, desc, method, opts)
      if method and not client:supports_method(method, buf) then
        return
      end
      opts = vim.tbl_extend("force", { buffer = buf, desc = desc }, opts or {})
      vim.keymap.set(mode, lhs, rhs, opts)
    end

    -- Go to (pickers: a single result jumps straight there)
    map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Goto definition", "textDocument/definition")
    -- nowait: fire at once instead of waiting for the built-in gr* maps.
    -- Use <leader>cr / <leader>ca for rename / code action instead of grn / gra.
    map("n", "gr", function() Snacks.picker.lsp_references() end, "References", "textDocument/references", { nowait = true })
    map("n", "gI", function() Snacks.picker.lsp_implementations() end, "Goto implementation", "textDocument/implementation")
    map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, "Goto type definition", "textDocument/typeDefinition")
    map("n", "gD", vim.lsp.buf.declaration, "Goto declaration", "textDocument/declaration")

    -- Signature help
    map("n", "gK", vim.lsp.buf.signature_help, "Signature help", "textDocument/signatureHelp")
    map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help", "textDocument/signatureHelp")

    -- Code actions
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action", "textDocument/codeAction")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename", "textDocument/rename")
    map("n", "<leader>cR", function() Snacks.rename.rename_file() end, "Rename file")
    map("n", "<leader>cl", function() Snacks.picker.lsp_config() end, "LSP info")

    -- Symbols
    map("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, "LSP symbols", "textDocument/documentSymbol")
    map("n", "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, "LSP workspace symbols", "workspace/symbol")

    -- Completion: let accepted items apply snippets/edits (config/completion.lua)
    if client:supports_method("textDocument/completion", buf) then
      vim.lsp.completion.enable(true, client.id, buf)
    end

    -- Inlay hints on by default (<leader>uh toggles)
    if client:supports_method("textDocument/inlayHint", buf) then
      vim.lsp.inlay_hint.enable(true, { bufnr = buf })
    end
  end,
})
