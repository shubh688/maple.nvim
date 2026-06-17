local keywords = require('maple.completion.keywords')
local config = require('maple.config')

local source = {}

local cmp_kinds = {
  Text = 1,
  Method = 2,
  Function = 3,
  Constructor = 4,
  Field = 5,
  Variable = 6,
  Class = 7,
  Interface = 8,
  Module = 9,
  Property = 10,
  Unit = 11,
  Value = 12,
  Enum = 13,
  Keyword = 14,
  Snippet = 15,
  Color = 16,
  File = 17,
  Reference = 18,
  Folder = 19,
  EnumMember = 20,
  Constant = 21,
  Struct = 22,
  Event = 23,
  Operator = 24,
  TypeParameter = 25,
}

local cached_items = nil

local function add_items(items, words, kind, detail)
  for _, word in ipairs(words) do
    table.insert(items, {
      label = word,
      kind = kind,
      detail = detail,
    })
  end
end

local function build_items()
  if cached_items then
    return cached_items
  end

  local items = {}
  add_items(items, keywords.keywords, cmp_kinds.Keyword, 'Maple keyword')
  add_items(items, keywords.constants, cmp_kinds.Constant, 'Maple constant')
  add_items(items, keywords.functions, cmp_kinds.Function, 'Maple function')
  add_items(items, keywords.packages, cmp_kinds.Module, 'Maple package')

  cached_items = items
  return items
end

function source.new()
  return setmetatable({}, { __index = source })
end

function source:get_keyword_pattern()
  return [[\k\+]]
end

function source:is_available()
  return vim.bo.filetype == 'maple' and config.get().completion.enabled
end

function source:complete(_, callback)
  callback(build_items())
end

function source:get_debug_name()
  return 'maple'
end

return source
