vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require('user.options')
require('user.keymaps')
require('user.autocommands')
require('user.plugins')
