local M = {}

local registered = false

function M.setup()
  local ok, cmp = pcall(require, 'cmp')
  if not ok then
    return false
  end

  if not registered then
    cmp.register_source('maple', require('maple.completion.source').new())
    registered = true
  end

  cmp.setup.filetype('maple', {
    sources = cmp.config.sources({
      { name = 'maple' },
      { name = 'buffer' },
    }),
  })

  return true
end

return M
