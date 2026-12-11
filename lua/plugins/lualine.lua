--------------------------------------------------------------------------------
-- Statusline: lualine (https://github.com/nvim-lualine/lualine.nvim)
-- One global statusline (laststatus=3 in options.lua), laid out as LazyVim:
--   mode | branch | diagnostics  icon path        diff | progress line:col | time
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

vim.o.showmode = false -- the mode is in the statusline, not the command line
vim.o.ruler = false -- so is the position (ruler would show on the dashboard)

-- File path relative to the file's git root (else ~-relative), with markers
local function path()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return "[No Name]"
  end
  local root = vim.fs.root(0, ".git")
  local rel = root and vim.fs.relpath(root, name) or vim.fn.fnamemodify(name, ":~:.")
  if vim.bo.modified then
    rel = rel .. " [+]"
  end
  if vim.bo.readonly or not vim.bo.modifiable then
    rel = rel .. " [RO]"
  end
  return rel
end

require("lualine").setup({
  options = {
    theme = "auto", -- picks catppuccin's theme from the colourscheme
    globalstatus = true,
    disabled_filetypes = { statusline = { "snacks_dashboard" } },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      {
        "diagnostics",
        symbols = { error = " ", warn = " ", info = " ", hint = " " },
      },
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      { path },
    },
    lualine_x = {
      {
        "diff",
        symbols = { added = " ", modified = " ", removed = " " },
        -- Counts from gitsigns rather than lualine running git itself
        source = function()
          local gs = vim.b.gitsigns_status_dict
          if gs then
            return { added = gs.added, modified = gs.changed, removed = gs.removed }
          end
        end,
      },
    },
    lualine_y = {
      { "progress", separator = " ", padding = { left = 1, right = 0 } },
      { "location", padding = { left = 0, right = 1 } },
    },
    lualine_z = {
      function()
        return " " .. os.date("%R")
      end,
    },
  },
})
