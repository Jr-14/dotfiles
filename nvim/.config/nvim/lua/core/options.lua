-- Set leaders before loading any mappings or plugins.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

-- Neo-tree handles directories.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = 'yes'
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.showmode = false
vim.opt.termguicolors = true
vim.opt.mouse = 'a'
vim.opt.wrap = false
vim.opt.breakindent = true
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.colorcolumn = '120'

vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.textwidth = 120

vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = 'split'
vim.opt.isfname:append('@-@')

vim.opt.undofile = true
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.completeopt = 'menuone,noselect'
vim.opt.updatetime = 50
vim.opt.timeoutlen = 250

-- Defer clipboard provider detection until after startup.
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)
