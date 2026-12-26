return {
  'tpope/vim-sleuth',
  -- Keep gb and gbc for block comments.
  { 'numToStr/Comment.nvim', opts = {} },
  {
    'kevinhwang91/nvim-ufo',
    dependencies = { 'kevinhwang91/promise-async' },
    event = 'BufReadPost',
    init = function()
      -- UFO manages folds itself; keep Neovim from closing them on edits.
      vim.opt.foldlevel = 99
      vim.opt.foldlevelstart = 99
    end,
    keys = function()
      local keys = {
        {
          'zr',
          function()
            require('ufo').openFoldsExceptKinds({ 'comment' })
          end,
          desc = 'Open all folds except comments',
        },
        {
          'zm',
          function()
            require('ufo').closeAllFolds()
          end,
          desc = 'Close all folds',
        },
      }
      for level = 1, 4 do
        keys[#keys + 1] = {
          'z' .. level,
          function()
            require('ufo').closeFoldsWith(level)
          end,
          desc = 'Close level ' .. level .. ' folds',
        }
      end
      return keys
    end,
    opts = {
      provider_selector = function(_, filetype)
        if vim.list_contains({ 'markdown', 'sh', 'css', 'html', 'python' }, filetype) then
          return { 'treesitter', 'indent' }
        end
        return { 'lsp', 'indent' }
      end,
      open_fold_hl_timeout = 800,
    },
  },
}
