--------------------------------------------------------------------------------
-- Markdown table of contents (a conform formatter, see plugins/conform.lua).
-- Replaces the markdown-toc CLI, which turns ò into o in anchors (#notaichean
-- for "Nòtaichean"), breaking the links for GitHub and marksman alike.
--
-- Same markers as markdown-toc: the list goes between <!-- toc --> and
-- <!-- tocstop --> (added if missing). Lists every ATX heading (# Foo) except
-- the first level-1 one (the title), indented by shiftwidth per level.
-- Anchors are made the way GitHub does: markup stripped, lowercased (accents
-- kept), punctuation dropped, each space a -, repeats get -1, -2, ...
-- Setext headings (Foo / ===) aren't seen, but prettier turns them into ATX,
-- so a second <leader>cf picks them up.
--------------------------------------------------------------------------------

local M = {}

local START = "^%s*<!%-%-%s*toc%s*%-%->%s*$"
local STOP = "^%s*<!%-%-%s*tocstop%s*%-%->%s*$"

-- Heading text as it reads when rendered (for the anchor)
local function plain(text)
  text = text:gsub("!%[([^%]]*)%]%b()", "%1") -- images
  text = text:gsub("%[([^%]]*)%]%b()", "%1") -- links
  text = text:gsub("%[([^%]]*)%]%b[]", "%1") -- reference links
  text = text:gsub("<[^>]+>", "") -- HTML tags
  text = text:gsub("`+", "")
  text = text:gsub("\\(%p)", "%1") -- escapes
  text = text:gsub("[*_]+(%S)", "%1"):gsub("(%S)[*_]+", "%1") -- emphasis
  text = text:gsub("~~", "")
  return text
end

-- Non-ASCII characters GitHub drops: punctuation and symbols, not letters,
-- marks or digits. An approximation of its \p{L}\p{M}\p{N} test.
-- Letters and digits among U+00A0-00BF: ª ² ³ µ ¹ º ¼ ½ ¾
local latin1_keep =
  { [0xAA] = 1, [0xB2] = 1, [0xB3] = 1, [0xB5] = 1, [0xB9] = 1, [0xBA] = 1, [0xBC] = 1, [0xBD] = 1, [0xBE] = 1 }

local function drop_codepoint(cp)
  return (cp >= 0xA0 and cp <= 0xBF and not latin1_keep[cp])
    or cp == 0xD7
    or cp == 0xF7
    or (cp >= 0x2000 and cp <= 0x2BFF) -- punctuation, arrows, maths, box drawing, dingbats...
    or (cp >= 0x3000 and cp <= 0x303F) -- CJK punctuation
    or (cp >= 0xFE00 and cp <= 0xFE0F) -- variation selectors (emoji)
    or cp >= 0x1F000 -- emoji
end

function M.slug(text)
  local s = vim.fn.tolower(vim.trim(plain(text))) -- tolower handles À as well as A
  local out = {}
  for _, ch in ipairs(vim.fn.split(s, "\\zs")) do
    if #ch == 1 then
      if ch:match("[%w_-]") then
        out[#out + 1] = ch
      elseif ch == " " then
        out[#out + 1] = "-"
      end
    elseif not drop_codepoint(vim.fn.char2nr(ch)) then
      out[#out + 1] = ch
    end
  end
  return table.concat(out)
end

-- One pass outside fenced code: the <!-- toc --> line's index, and every ATX
-- heading as { level, text }
local function scan(lines)
  local marker, found, fence = nil, {}, nil
  for i, line in ipairs(lines) do
    local f = line:match("^ ? ? ?(```+)") or line:match("^ ? ? ?(~~~+)")
    if fence then
      if f and f:sub(1, 1) == fence:sub(1, 1) and #f >= #fence and line:match("^%s*[`~]+%s*$") then
        fence = nil
      end
    elseif f then
      fence = f
    elseif not marker and line:match(START) then
      marker = i
    else
      local hashes, text = line:match("^ ? ? ?(#+)%s+(.-)%s*$")
      if not hashes then
        hashes, text = line:match("^ ? ? ?(#+)$"), ""
      end
      if hashes and #hashes <= 6 then
        text = text:gsub("%s+#+$", ""):gsub("^#+$", "") -- closing ### is optional
        found[#found + 1] = { level = #hashes, text = text }
      end
    end
  end
  return marker, found
end

function M.has_marker(lines)
  return (scan(lines)) ~= nil
end

-- The buffer's lines with the table of contents (re)built
function M.update(lines, indent)
  local start, all = scan(lines)
  if not start then
    return lines
  end
  local stop
  for i = start + 1, #lines do
    if lines[i]:match(STOP) then
      stop = i
      break
    end
  end

  local seen, entries, skipped_title, min_level = {}, {}, false, 7
  for _, h in ipairs(all) do
    local base = M.slug(h.text)
    local n = seen[base]
    seen[base] = (n or 0) + 1
    local anchor = n and (base .. "-" .. n) or base
    if h.level == 1 and not skipped_title then
      skipped_title = true
    elseif h.text ~= "" then
      -- Link text keeps its markup, minus links (a link can't contain one)
      local label = h.text:gsub("!?%[([^%]]*)%]%b()", "%1")
      entries[#entries + 1] = { level = h.level, line = ("[%s](#%s)"):format(label, anchor) }
      min_level = math.min(min_level, h.level)
    end
  end

  local toc = { "" }
  for _, e in ipairs(entries) do
    toc[#toc + 1] = indent:rep(e.level - min_level) .. "- " .. e.line
  end
  if #entries > 0 then
    toc[#toc + 1] = ""
  end
  toc[#toc + 1] = "<!-- tocstop -->"

  local result = vim.list_slice(lines, 1, start)
  vim.list_extend(result, toc)
  vim.list_extend(result, lines, (stop or start) + 1, #lines)
  return result
end

return M
