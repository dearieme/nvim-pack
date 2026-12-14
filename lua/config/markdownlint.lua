--------------------------------------------------------------------------------
-- Where to run markdownlint-cli2 from (used by plugins/lint.lua and
-- plugins/conform.lua).
--
-- Neovim sends it the buffer on stdin, and then it only reads a config in its
-- working directory. So run it from the nearest directory above the file that
-- has a markdownlint config: a project's own config wins, otherwise
-- ~/.markdownlint-cli2.yaml. With no config anywhere, use the file's directory
-- (the built-in defaults apply).
--------------------------------------------------------------------------------

local config_files = {
  ".markdownlint-cli2.jsonc",
  ".markdownlint-cli2.yaml",
  ".markdownlint-cli2.cjs",
  ".markdownlint-cli2.mjs",
  ".markdownlint.jsonc",
  ".markdownlint.json",
  ".markdownlint.yaml",
  ".markdownlint.yml",
  ".markdownlint.cjs",
  ".markdownlint.mjs",
}

return function(buf)
  return vim.fs.root(buf, config_files) or vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
end
