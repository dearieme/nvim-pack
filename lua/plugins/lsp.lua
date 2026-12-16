--------------------------------------------------------------------------------
-- LSP: Neovim's built-in client (vim.lsp.config / vim.lsp.enable)
--
-- nvim-lspconfig (https://github.com/neovim/nvim-lspconfig) is only a
-- collection of default server configs (lsp/<name>.lua: cmd, filetypes,
-- root markers). vim.lsp.config() below merges my settings on top, and
-- vim.lsp.enable() starts each server for its filetypes.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/neovim/nvim-lspconfig" })

-- perlnavigator's symbol ranges run past the text: packages end a line or two
-- after the end of the file and every symbol ends at column 100. Snacks'
-- symbol pickers (<leader>ss / sS) highlight that range in the preview and
-- error. Pull each end back inside the file; for files that aren't open (from
-- workspace symbols) just end the range where it starts.
local function fix_symbol_ranges(symbols, request_uri)
  local lines = {} -- uri -> buffer lines, or false when the file isn't loaded
  local function clamp(uri, range)
    if lines[uri] == nil then
      local buf = vim.fn.bufnr(vim.uri.to_fname(uri))
      lines[uri] = buf ~= -1 and vim.api.nvim_buf_is_loaded(buf) and vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        or false
    end
    local text, e = lines[uri], range["end"]
    if not text then
      range["end"] = { line = range.start.line, character = range.start.character }
    elseif e.line >= #text then
      range["end"] = { line = #text - 1, character = #text[#text] }
    else
      e.character = math.min(e.character, #text[e.line + 1])
    end
  end
  local function walk(list, uri)
    for _, s in ipairs(list) do
      if s.location then -- SymbolInformation (flat, carries its own uri)
        clamp(s.location.uri, s.location.range)
      elseif s.range then -- DocumentSymbol (nested, uri from the request)
        clamp(uri, s.range)
        if s.selectionRange then
          clamp(uri, s.selectionRange)
        end
        walk(s.children or {}, uri)
      end
    end
  end
  walk(symbols, request_uri)
end

-- Per-server settings (merged over nvim-lspconfig's defaults)
vim.lsp.config("perlnavigator", {
  settings = {
    perlnavigator = {
      -- Where WCN's modules are; $workspaceFolder is the project (git) root, so this
      -- works wherever the repo is checked out. (perl's own @INC is searched too.)
      includePaths = { "$workspaceFolder/WCN/lib", "$workspaceFolder/WCN/t/lib" },
      perlcriticEnabled = false,
      perlParams = { "-T" },
    },
  },
  -- Fix symbol ranges in every symbol response, whoever asked for them
  -- (snacks talks to the client directly, bypassing Neovim's handlers)
  on_init = function(client)
    local request = client.request
    client.request = function(self, method, params, handler, bufnr)
      if method == "textDocument/documentSymbol" or method == "workspace/symbol" then
        local inner = handler or self.handlers[method] or vim.lsp.handlers[method]
        local uri = params and params.textDocument and params.textDocument.uri
        handler = function(err, result, ...)
          if type(result) == "table" then
            fix_symbol_ranges(result, uri)
          end
          if inner then
            return inner(err, result, ...)
          end
        end
      end
      return request(self, method, params, handler, bufnr)
    end
  end,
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
    -- Close the completion menu first: while it's open the signature doesn't show
    map("i", "<C-k>", function()
      if vim.fn.pumvisible() == 1 then
        vim.api.nvim_feedkeys(vim.keycode("<C-e>"), "n", false)
      end
      vim.schedule(vim.lsp.buf.signature_help)
    end, "Signature help", "textDocument/signatureHelp")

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
