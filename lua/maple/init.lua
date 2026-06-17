local M = {}

local config = require('maple.config')
local commands = require('maple.commands')
local keymaps = require('maple.keymaps')

local did_commands = false
local did_plug_maps = false

function M.setup(opts)
  local cfg = config.setup(opts or {})

  if not did_commands then
    commands.setup()
    did_commands = true
  end

  if not did_plug_maps then
    keymaps.setup_plug_mappings()
    did_plug_maps = true
  end

  if cfg.completion.enabled then
    local ok, completion = pcall(require, 'maple.completion')
    if ok then
      completion.setup()
    end
  end

  return cfg
end

M.config = config
M.repl = require('maple.repl')

return M
