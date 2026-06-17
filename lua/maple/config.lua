local M = {}

local function default_maple_cmd()
  if vim.fn.has('win32') == 1 or vim.fn.has('win64') == 1 then
    return 'cmaple'
  end
  return 'maple'
end

M.defaults = {
  repl = {
    cmd = nil, -- nil means platform default: maple or cmaple
    args = {},
    direction = 'vertical', -- 'vertical', 'horizontal', 'float', or 'tab'
    size = 0.4,
    float_opts = {
      border = 'rounded',
      width = 0.8,
      height = 0.8,
    },
    auto_start = true,
    auto_scroll = true,
    autosave_before_read = true,
    buffer_name = 'Maple REPL',
  },
  completion = {
    enabled = true,
  },
  keymaps = {
    enabled = true,
    prefix = '<localleader>',
    enter_sends = true,
  },
}

M.options = {}

local function deep_merge(base, override)
  local result = vim.deepcopy(base)
  for k, v in pairs(override or {}) do
    if type(v) == 'table' and type(result[k]) == 'table' then
      result[k] = deep_merge(result[k], v)
    else
      result[k] = v
    end
  end
  return result
end

local function normalize(opts)
  opts.repl = opts.repl or {}
  if opts.repl.cmd == nil or opts.repl.cmd == '' then
    opts.repl.cmd = default_maple_cmd()
  end
  opts.repl.args = opts.repl.args or {}
  return opts
end

function M.setup(opts)
  M.options = normalize(deep_merge(M.defaults, opts or {}))
  return M.options
end

function M.get()
  if vim.tbl_isempty(M.options) then
    M.options = normalize(vim.deepcopy(M.defaults))
  end
  return M.options
end

return M
