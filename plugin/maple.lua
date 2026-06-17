-- Plugin entry point for maple.nvim
if vim.g.loaded_maple_nvim then
  return
end
vim.g.loaded_maple_nvim = true

-- Initialize commands and <Plug> mappings with defaults.
-- Users may call require("maple").setup(opts) later; configuration is merged.
require("maple").setup()
