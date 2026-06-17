local M = {}

local repl = require('maple.repl')
local config = require('maple.config')

function M.setup_plug_mappings()
  vim.keymap.set('n', '<Plug>(maple-start)', repl.start, { desc = 'Start Maple REPL' })
  vim.keymap.set('n', '<Plug>(maple-stop)', repl.stop, { desc = 'Stop Maple REPL' })
  vim.keymap.set('n', '<Plug>(maple-toggle)', repl.toggle, { desc = 'Toggle Maple REPL' })
  vim.keymap.set('n', '<Plug>(maple-focus)', repl.focus, { desc = 'Focus Maple REPL' })

  vim.keymap.set('n', '<Plug>(maple-send-line)', repl.send_line, { desc = 'Send line to Maple' })
  vim.keymap.set('x', '<Plug>(maple-send-selection)', function()
    vim.cmd('normal! ' .. vim.api.nvim_replace_termcodes('<Esc>', true, false, true))
    repl.send_selection()
  end, { desc = 'Send selection to Maple' })
  vim.keymap.set('n', '<Plug>(maple-send-buffer)', repl.send_buffer, { desc = 'Send buffer to Maple' })
  vim.keymap.set('n', '<Plug>(maple-read-file)', repl.read_file, { desc = 'Read current file in Maple' })

  vim.keymap.set('n', '<Plug>(maple-help-cursor)', repl.help_cursor, { desc = 'Maple help for word under cursor' })
  vim.keymap.set('n', '<Plug>(maple-usage-cursor)', repl.usage_cursor, { desc = 'Maple usage for word under cursor' })
  vim.keymap.set('n', '<Plug>(maple-examples-cursor)', repl.examples_cursor, { desc = 'Maple examples for word under cursor' })
end

function M.setup_buffer_keymaps(bufnr)
  local opts = config.get()
  if not opts.keymaps.enabled then
    return
  end

  local prefix = opts.keymaps.prefix
  local map_opts = { buffer = bufnr, silent = true }

  if opts.keymaps.enter_sends then
    vim.keymap.set('n', '<CR>', repl.send_line, vim.tbl_extend('force', map_opts, { desc = 'Send line to Maple' }))
    vim.keymap.set('x', '<CR>', function()
      vim.cmd('normal! ' .. vim.api.nvim_replace_termcodes('<Esc>', true, false, true))
      repl.send_selection()
    end, vim.tbl_extend('force', map_opts, { desc = 'Send selection to Maple' }))
  end

  vim.keymap.set('n', prefix .. 's', repl.toggle, vim.tbl_extend('force', map_opts, { desc = 'Toggle Maple REPL' }))
  vim.keymap.set('n', prefix .. 'o', repl.start, vim.tbl_extend('force', map_opts, { desc = 'Start Maple REPL' }))
  vim.keymap.set('n', prefix .. 'c', repl.stop, vim.tbl_extend('force', map_opts, { desc = 'Stop Maple REPL' }))
  vim.keymap.set('n', prefix .. 'f', repl.focus, vim.tbl_extend('force', map_opts, { desc = 'Focus Maple REPL' }))
  vim.keymap.set('n', prefix .. 'b', repl.send_buffer, vim.tbl_extend('force', map_opts, { desc = 'Send buffer to Maple' }))
  vim.keymap.set('n', prefix .. 'r', repl.read_file, vim.tbl_extend('force', map_opts, { desc = 'Read file in Maple' }))

  vim.keymap.set('n', 'K', repl.help_cursor, vim.tbl_extend('force', map_opts, { desc = 'Maple help for word under cursor' }))
  vim.keymap.set('n', prefix .. 'h', repl.help_cursor, vim.tbl_extend('force', map_opts, { desc = 'Maple help for word under cursor' }))
  vim.keymap.set('n', prefix .. 'u', repl.usage_cursor, vim.tbl_extend('force', map_opts, { desc = 'Maple usage for word under cursor' }))
  vim.keymap.set('n', prefix .. 'x', repl.examples_cursor, vim.tbl_extend('force', map_opts, { desc = 'Maple examples for word under cursor' }))
end

return M
