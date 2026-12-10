-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- skip the python3 provider lookup (~40ms on every .py open); no plugin here needs it
vim.g.loaded_python3_provider = 0

-- disable autoformat
vim.g.autoformat = false

local opt = vim.opt
-- Relative line numbers
opt.relativenumber = false
-- wrap the content
opt.wrap = true
