local M = {}

local health = vim.health

local function start(name)
  if health.start then
    health.start(name)
  else
    health.report_start(name)
  end
end

local function ok(msg)
  if health.ok then
    health.ok(msg)
  else
    health.report_ok(msg)
  end
end

local function warn(msg)
  if health.warn then
    health.warn(msg)
  else
    health.report_warn(msg)
  end
end

local function error_(msg)
  if health.error then
    health.error(msg)
  else
    health.report_error(msg)
  end
end

local function info(msg)
  if health.info then
    health.info(msg)
  else
    health.report_info(msg)
  end
end

local function command_display(cmd, args)
  if type(cmd) == 'table' then
    return table.concat(cmd, ' ')
  end
  local pieces = { cmd }
  vim.list_extend(pieces, args or {})
  return table.concat(pieces, ' ')
end

local function executable_name(cmd)
  if type(cmd) == 'table' then
    return cmd[1]
  end
  return cmd
end

function M.check()
  start('maple.nvim')

  if vim.fn.has('nvim-0.8.0') == 1 then
    ok('Neovim version >= 0.8.0')
  else
    error_('Neovim version >= 0.8.0 required')
  end

  local cfg = require('maple.config').get()
  local exe = executable_name(cfg.repl.cmd)
  if exe and vim.fn.executable(exe) == 1 then
    ok('Maple command found: ' .. exe)
  else
    warn('Maple command not found: ' .. tostring(exe))
    info("Configure it with require('maple').setup({ repl = { cmd = '/path/to/maple' } })")
    if vim.fn.has('win32') == 1 or vim.fn.has('win64') == 1 then
      info('On Windows, command-line Maple is usually cmaple.')
    else
      info('On Linux/macOS, command-line Maple is usually maple.')
    end
  end

  local has_cmp = pcall(require, 'cmp')
  if has_cmp then
    ok('nvim-cmp found')
  else
    info('nvim-cmp not found; Maple keyword completion is disabled')
  end

  start('Configuration')
  ok('REPL command: ' .. command_display(cfg.repl.cmd, cfg.repl.args))
  ok('REPL direction: ' .. cfg.repl.direction)
  ok('REPL size: ' .. tostring(cfg.repl.size))
  ok('Auto-start REPL: ' .. tostring(cfg.repl.auto_start))
  ok('Auto-scroll REPL: ' .. tostring(cfg.repl.auto_scroll))
  ok('Autosave before read: ' .. tostring(cfg.repl.autosave_before_read))
  ok('Completion enabled: ' .. tostring(cfg.completion.enabled))
  ok('Keymaps enabled: ' .. tostring(cfg.keymaps.enabled))
end

return M
