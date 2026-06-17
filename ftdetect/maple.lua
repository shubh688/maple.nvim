-- Filetype detection for Maple language files.
-- Maple's standard plain-text source extension is .mpl, but some projects use
-- .mm for Maple modules/source files. 
--
-- Put this in init.lua before loading maple.nvim if you want Neovim's normal
-- .mm handling instead:
--   vim.g.maple_nvim_detect_mm = false
local extensions = {
  mpl = 'maple',
}

if vim.g.maple_nvim_detect_mm ~= false then
  extensions.mm = 'maple'
end

vim.filetype.add({
  extension = extensions,
})
