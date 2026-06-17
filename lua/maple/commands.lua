local M = {}

local repl = require('maple.repl')

local subcommands = {
  start = {
    fn = repl.start,
    desc = 'Start the Maple REPL',
  },
  stop = {
    fn = repl.stop,
    desc = 'Stop the Maple REPL',
  },
  toggle = {
    fn = repl.toggle,
    desc = 'Toggle REPL visibility',
  },
  show = {
    fn = repl.show,
    desc = 'Show the REPL window',
  },
  hide = {
    fn = repl.hide,
    desc = 'Hide the REPL window',
  },
  focus = {
    fn = repl.focus,
    desc = 'Focus the REPL window',
  },
  send = {
    fn = function(args)
      if args and args ~= '' then
        repl.send(args)
      else
        vim.notify('Usage: :Maple send {code}', vim.log.levels.WARN)
      end
    end,
    desc = 'Send code to Maple',
    nargs = true,
  },
  buffer = {
    fn = repl.send_buffer,
    desc = 'Send the current buffer to Maple',
  },
  read = {
    fn = function(args)
      repl.read_file(args ~= '' and args or nil)
    end,
    desc = 'Read a file in Maple',
    nargs = true,
  },
  run = {
    fn = function(args)
      repl.read_file(args ~= '' and args or nil)
    end,
    desc = 'Alias for :Maple read',
    nargs = true,
  },
  restart = {
    fn = repl.restart,
    desc = 'Restart the Maple kernel session',
  },
  help = {
    fn = function(args)
      if args and args ~= '' then
        repl.help(args, '?')
      else
        repl.help_cursor()
      end
    end,
    desc = 'Show Maple help for a topic',
    nargs = true,
  },
  usage = {
    fn = function(args)
      if args and args ~= '' then
        repl.help(args, '??')
      else
        repl.usage_cursor()
      end
    end,
    desc = 'Show Maple usage for a topic',
    nargs = true,
  },
  examples = {
    fn = function(args)
      if args and args ~= '' then
        repl.help(args, '???')
      else
        repl.examples_cursor()
      end
    end,
    desc = 'Show Maple examples for a topic',
    nargs = true,
  },
}

local function sorted_keys(tbl)
  local keys = vim.tbl_keys(tbl)
  table.sort(keys)
  return keys
end

local function complete_subcommands(arg_lead)
  local matches = {}
  for _, name in ipairs(sorted_keys(subcommands)) do
    if name:sub(1, #arg_lead) == arg_lead then
      table.insert(matches, name)
    end
  end
  return matches
end

local function handle_command(opts)
  local args = opts.fargs
  local subcmd = args[1]

  if not subcmd then
    repl.toggle()
    return
  end

  local handler = subcommands[subcmd]
  if not handler then
    vim.notify('Unknown :Maple subcommand: ' .. subcmd, vim.log.levels.ERROR)
    vim.notify('Available: ' .. table.concat(sorted_keys(subcommands), ', '), vim.log.levels.INFO)
    return
  end

  if handler.nargs then
    handler.fn(table.concat(vim.list_slice(args, 2), ' '))
  else
    handler.fn()
  end
end

function M.setup()
  pcall(vim.api.nvim_del_user_command, 'Maple')
  vim.api.nvim_create_user_command('Maple', handle_command, {
    nargs = '*',
    complete = function(arg_lead, cmd_line, _)
      local args = vim.split(cmd_line, '%s+', { trimempty = true })
      if #args <= 2 then
        return complete_subcommands(arg_lead)
      end
      return {}
    end,
    desc = 'Maple commands',
  })
end

return M
