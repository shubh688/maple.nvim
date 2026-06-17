-- Buffer-local settings for Maple files.

if vim.b.did_ftplugin_maple then
  return
end
vim.b.did_ftplugin_maple = true

vim.bo.commentstring = '# %s'
vim.bo.comments = 's1:(*,mb:*,ex:*),:#'
vim.bo.tabstop = 4
vim.bo.shiftwidth = 4
vim.bo.expandtab = true
vim.bo.suffixesadd = '.mpl,.mm'

vim.b.undo_ftplugin = table.concat({
  'setlocal commentstring<',
  'setlocal comments<',
  'setlocal tabstop<',
  'setlocal shiftwidth<',
  'setlocal expandtab<',
  'setlocal suffixesadd<',
}, ' | ')

local ok, keymaps = pcall(require, 'maple.keymaps')
if ok then
  keymaps.setup_buffer_keymaps(vim.api.nvim_get_current_buf())
end
