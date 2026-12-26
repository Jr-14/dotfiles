vim.opt_local.tabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.softtabstop = 0
vim.opt_local.expandtab = false

-- The Go ftplugin already restores the other indentation options.
vim.b.undo_ftplugin = vim.b.undo_ftplugin .. ' | setlocal tabstop<'
