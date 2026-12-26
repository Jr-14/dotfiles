return {
  {
    'slick-theme/nvim',
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme('slick-zesty-yellow')
    end,
  },
  {
    'nvim-lualine/lualine.nvim',
    opts = {
      options = {
        icons_enabled = true,
        theme = 'auto',
        component_separators = '|',
        section_separators = '',
      },
    },
  },
  { 'lukas-reineke/indent-blankline.nvim', main = 'ibl', opts = {} },
  { 'folke/which-key.nvim', opts = {} },
  {
    'chomosuke/typst-preview.nvim',
    version = '1.*',
    lazy = false,
    opts = { dependencies_bin = { tinymist = 'tinymist' } },
    keys = {
      { '<leader>tu', '<Cmd>TypstPreviewUpdate<CR>', desc = 'Update Typst preview' },
      { '<leader>tp', '<Cmd>TypstPreview<CR>', desc = 'Start Typst preview' },
      { '<leader>ts', '<Cmd>TypstPreviewStop<CR>', desc = 'Stop Typst preview' },
      { '<leader>tt', '<Cmd>TypstPreviewToggle<CR>', desc = 'Toggle Typst preview' },
      { '<leader>tfc', '<Cmd>TypstPreviewFollowCursor<CR>', desc = 'Follow cursor in Typst preview' },
      { '<leader>tfn', '<Cmd>TypstPreviewNoFollowCursor<CR>', desc = 'Stop following cursor in Typst preview' },
    },
  },
}
