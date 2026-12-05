-- Leader must be set before lazy.nvim registers plugin keymaps
vim.g.mapleader = ","

require "core.options"
require "core.keymaps"
require "core.autocmds"
require "core.lazy"
