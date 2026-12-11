-- Leader must be set before lazy.nvim registers plugin keymaps
vim.g.mapleader = " "
vim.g.maplocalleader = ","

require "core.options"
require "core.keymaps"
require "core.autocmds"
require "core.lazy"
