--------------------------------------------------------------------------------
-- mini.surround (https://github.com/nvim-mini/mini.surround)
-- Add / delete / replace surrounding brackets, quotes, tags, function calls.
--   gsa{motion}{char}  add       gsaiw"  ->  "word"     (visual: gsa{char})
--   gsd{char}          delete    gsd(    (a) -> a
--   gsr{old}{new}      replace   gsr"'   "a" -> 'a'
--   gsf / gsF{char}    find next / previous surrounding
--   gsh{char}          highlight it briefly
-- {char}: ( [ { < give padding with spaces, ) ] } > don't; q any quote,
-- b any bracket, t tag (asks for name), f function call (asks for name),
-- ? asks for left/right text. Append n / l (e.g. gsdn") for the next /
-- previous one on the line. "gs" is Vim's rarely useful :sleep, so it's free.
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/nvim-mini/mini.surround" })

require("mini.surround").setup({
  mappings = {
    add = "gsa",
    delete = "gsd",
    find = "gsf",
    find_left = "gsF",
    highlight = "gsh",
    replace = "gsr",
    update_n_lines = "gsn", -- change how many lines are searched (n_lines)
  },
})
