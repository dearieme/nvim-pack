--------------------------------------------------------------------------------
-- mini.ai (https://github.com/nvim-mini/mini.ai)
-- Extends a/i textobjects. Built in: brackets ( [ { < and b (any bracket),
-- quotes " ' ` and q (any quote), a (argument), t (tag), f (function call,
-- replaced by u below), ? (ask for delimiters). Prefix n/l for the next/last
-- one on the line, e.g. cin( or dal". Movement: g[ / g] go to the start/end
-- of a textobject, e.g. g[( .
--------------------------------------------------------------------------------

vim.pack.add({ "https://github.com/nvim-mini/mini.ai" })

local ai = require("mini.ai")

ai.setup({
  n_lines = 500, -- search this many lines around the cursor (default 50)
  custom_textobjects = {
    -- Treesitter (queries from plugins/textobjects.lua)
    f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }), -- function / sub
    c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }), -- class / package / section
    o = ai.gen_spec.treesitter({ -- code block
      a = { "@block.outer", "@conditional.outer", "@loop.outer" },
      i = { "@block.inner", "@conditional.inner", "@loop.inner" },
    }),
    -- Patterns
    d = { "%f[%d]%d+" }, -- digits
    e = { -- one part of a camelCase / snake_case word
      { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
      "^().*()$",
    },
    u = ai.gen_spec.function_call(), -- call ("usage"): foo(..), obj.method(..)
    U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }), -- call, name without dots
  },
})
