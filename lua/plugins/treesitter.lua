--------------------------------------------------------------------------------
-- Treesitter: nvim-treesitter (https://github.com/nvim-treesitter/nvim-treesitter)
--
-- Neovim itself does the highlighting, folding and injections; this plugin
-- (main branch) installs parsers + queries and provides an indentexpr.
-- Neovim bundles parsers for c, lua, markdown, query, vim and vimdoc;
-- installing them here keeps parser and query versions in step with the
-- plugin. Installed into stdpath("data")/site/{parser,queries}.
--------------------------------------------------------------------------------

local group = vim.api.nvim_create_augroup("my_treesitter", { clear = true })

-- Parsers must match the plugin version, so rebuild them whenever
-- nvim-treesitter is updated (vim.pack has no build step; this replaces
-- lazy.nvim's `build = ":TSUpdate"`). Registered before vim.pack.add so it
-- also catches events from the add below.
vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  callback = function(ev)
    local data = ev.data
    if data.spec.name == "nvim-treesitter" and data.kind == "update" then
      if not data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

-- Asynchronous, and a no-op for parsers that are already installed. On the
-- very first start, reopen files once the install has finished.
require("nvim-treesitter").install({
  -- Mine
  "bash",
  "html",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "perl", -- marked "unstable" upstream: highlights, folds, injections; no indents
  "pod",
  "yaml",
  -- Injected into other languages (<script>/<style>, regexes, format strings)
  "css",
  "javascript",
  "printf",
  "regex",
  -- Config / data
  "toml",
  "xml",
  -- Neovim's own
  "luadoc",
  "query",
  "vim",
  "vimdoc",
})

-- Start treesitter for any buffer whose filetype has a parser. Folding needs
-- nothing here: options.lua sets foldexpr to vim.treesitter.foldexpr().
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev)
    if not pcall(vim.treesitter.start, ev.buf) then
      return -- no parser for this filetype: keep regex syntax
    end
    -- Treesitter indent (experimental) only where the language has an indents
    -- query; otherwise keep the filetype's built-in indent script (e.g. Perl).
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if lang and vim.treesitter.query.get(lang, "indents") then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
