--------------------------------------------------------------------------------
-- Treesitter textobjects (https://github.com/nvim-treesitter/nvim-treesitter-textobjects)
-- Provides "textobjects" queries (@function.outer, @class.inner, ...) for
-- many languages, used by mini.ai (plugins/mini-ai.lua) for af/ic/... and
-- here for ]f / [c / ]a style movement.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter-textobjects" })

require("nvim-treesitter-textobjects").setup({
  move = { set_jumps = true }, -- moves are added to the jumplist (<C-o> back)
})

-- [key] = { move function, query, description }
-- Lowercase: start of the thing; uppercase: its end.
local moves = {
  ["]f"] = { "goto_next_start", "@function.outer", "Next function start" },
  ["]F"] = { "goto_next_end", "@function.outer", "Next function end" },
  ["[f"] = { "goto_previous_start", "@function.outer", "Prev function start" },
  ["[F"] = { "goto_previous_end", "@function.outer", "Prev function end" },
  ["]c"] = { "goto_next_start", "@class.outer", "Next class start" },
  ["]C"] = { "goto_next_end", "@class.outer", "Next class end" },
  ["[c"] = { "goto_previous_start", "@class.outer", "Prev class start" },
  ["[C"] = { "goto_previous_end", "@class.outer", "Prev class end" },
  ["]a"] = { "goto_next_start", "@parameter.inner", "Next argument" },
  ["]A"] = { "goto_next_end", "@parameter.inner", "Next argument end" },
  ["[a"] = { "goto_previous_start", "@parameter.inner", "Prev argument" },
  ["[A"] = { "goto_previous_end", "@parameter.inner", "Prev argument end" },
}

-- Buffer-local, and only for filetypes that have textobjects queries, so
-- elsewhere keys like ]c keep their built-in meaning.
local function attach(buf)
  local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
  local ok, textobjects = pcall(vim.treesitter.query.get, lang or "", "textobjects")
  if not (ok and textobjects) then
    return
  end
  for key, m in pairs(moves) do
    local method, query, desc = m[1], m[2], m[3]
    vim.keymap.set({ "n", "x", "o" }, key, function()
      -- In diff mode ]c / [c keep their meaning: next/prev change
      if vim.wo.diff and key:find("[cC]") then
        return vim.cmd("normal! " .. key)
      end
      require("nvim-treesitter-textobjects.move")[method](query, "textobjects")
    end, { buffer = buf, desc = desc, silent = true })
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("my_textobject_moves", { clear = true }),
  callback = function(ev)
    attach(ev.buf)
  end,
})
