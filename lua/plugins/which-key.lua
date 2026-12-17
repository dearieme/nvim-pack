--------------------------------------------------------------------------------
-- which-key (https://github.com/folke/which-key.nvim)
-- After a prefix key (<leader>, g, ], z, d/c/y + a/i, ...) a popup lists what
-- can follow, using each keymap's `desc`. The spec below only names groups.
--   <leader>?   keymaps local to this buffer (LSP, gitsigns, ...)
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/folke/which-key.nvim" })

local wk = require("which-key")

wk.setup({
  preset = "helix", -- narrow list at the bottom right, as LazyVim
  spec = {
    {
      mode = { "n", "x" },
      { "<leader><tab>", group = "tabs" },
      { "<leader>c", group = "code" },
      { "<leader>f", group = "file/find" },
      { "<leader>g", group = "git" },
      { "<leader>gh", group = "hunks" },
      { "<leader>s", group = "search" },
      { "<leader>u", group = "ui" },
      { "<leader>x", group = "diagnostics/quickfix" },
      { "[", group = "prev" },
      { "]", group = "next" },
      { "g", group = "goto" },
      { "gs", group = "surround" },
      { "z", group = "fold" },
      -- <leader>b also lists open buffers (press 1-9 to switch)
      { "<leader>b", group = "buffer", expand = function() return require("which-key.extras").expand.buf() end },
      -- <leader>w is a proxy for <C-w>: all window commands
      { "<leader>w", group = "windows", proxy = "<c-w>", expand = function() return require("which-key.extras").expand.win() end },
      { "gx", desc = "Open with system app" },
    },
  },
})

-- Registers popup (" and insert <C-r>): which-key lists * and + only once
-- Neovim's clipboard provider is loaded, which otherwise happens on first use
-- of the clipboard. has() loads it.
-- On a remote machine with no clipboard tool, the provider is the terminal
-- itself (OSC 52): reading it can prompt or be slow, so list * and + without
-- previews there.
local registers = require("which-key.plugins.registers") ---@type any
local expand_registers, all_registers = registers.expand, registers.registers
registers.expand = function()
  local osc52 = vim.fn.has("clipboard") == 1 and vim.fn["provider#clipboard#Executable"]() == "OSC 52"
  registers.registers = osc52 and all_registers:gsub("[*+]", "") or all_registers
  local items = expand_registers()
  if osc52 then
    table.insert(items, 1, { key = "*", desc = "selection clipboard", value = "(via terminal, no preview)" })
    table.insert(items, 2, { key = "+", desc = "system clipboard", value = "(via terminal, no preview)" })
  end
  return items
end

vim.keymap.set("n", "<leader>?", function()
  wk.show({ global = false })
end, { desc = "Buffer keymaps (which-key)" })

--------------------------------------------------------------------------------
-- Names for mini.ai's textobjects (plugins/mini-ai.lua), which it creates
-- without descriptions: shown after d/c/y/v + a/i (and an/in/al/il).
--------------------------------------------------------------------------------
local objects = {
  { " ", "whitespace" },
  { '"', '" string' },
  { "'", "' string" },
  { "`", "` string" },
  { "q", "quote `\"'" },
  { "(", "() block" },
  { ")", "() block with ws" },
  { "[", "[] block" },
  { "]", "[] block with ws" },
  { "{", "{} block" },
  { "}", "{} block with ws" },
  { "<", "<> block" },
  { ">", "<> block with ws" },
  { "b", ")]} block" },
  { "t", "tag" },
  { "a", "argument" },
  { "?", "user prompt" },
  { "f", "function" },
  { "c", "class" },
  { "o", "block, conditional, loop" },
  { "d", "digit(s)" },
  { "e", "CamelCase / snake_case part" },
  { "u", "use/call" },
  { "U", "use/call without dot" },
}
local prefixes = { a = "around", i = "inside", an = "next", ["in"] = "next", al = "last", il = "last" }
local spec = { mode = { "o", "x" } }
for prefix, group in pairs(prefixes) do
  spec[#spec + 1] = { prefix, group = group }
  for _, obj in ipairs(objects) do
    -- "with ws" (whitespace) only applies to the "around" forms
    local desc = prefix:sub(1, 1) == "i" and obj[2]:gsub(" with ws", "") or obj[2]
    spec[#spec + 1] = { prefix .. obj[1], desc = desc }
  end
end
wk.add(spec, { notify = false })
