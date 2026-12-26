return {
  {
    'nvim-telescope/telescope.nvim',
    branch = 'master', -- v0.2.2 still uses vim.F.if_nil.
    dependencies = {
      {
        'nvim-lua/plenary.nvim',
        -- Upstream PR #685 uses vim.nonnil on Neovim 0.13.
        commit = 'eded66082f641f42cad18734c29be6a039fd8cc3',
      },
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function()
          return vim.fn.executable('make') == 1
        end,
      },
    },
    config = function()
      local telescope = require('telescope')
      local builtin = require('telescope.builtin')
      telescope.setup({
        defaults = {
          mappings = { i = { ['<C-u>'] = false, ['<C-d>'] = false } },
        },
        pickers = {
          buffers = { mappings = { n = { dd = 'delete_buffer' } } },
          find_files = {
            find_command = {
              'rg',
              '--no-ignore',
              '--hidden',
              '--files',
              '-g',
              '!**/node_modules/*',
              '-g',
              '!**/.git/*',
            },
          },
          marks = {
            mappings = {
              i = { ['<C-d>'] = 'delete_mark' },
              n = { ['<C-d>'] = 'delete_mark' },
            },
          },
        },
      })
      pcall(telescope.load_extension, 'fzf')

      local function map(keys, action, desc)
        vim.keymap.set('n', '<leader>' .. keys, action, { desc = desc })
      end

      map('?', builtin.oldfiles, 'Recently opened files')
      map('<space>', builtin.buffers, 'Find buffers')
      map('/', function()
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown({
          winblend = 10,
          previewer = true,
        }))
      end, 'Search current buffer')
      map('sf', builtin.find_files, 'Search files')
      map('sh', builtin.help_tags, 'Search help')
      map('sw', builtin.grep_string, 'Search current word')
      map('sr', builtin.live_grep, 'Live grep')
      map('sd', builtin.diagnostics, 'Search diagnostics')
      map('sg', builtin.git_files, 'Search Git files')
      map('sc', builtin.git_status, 'Git status')
      map('ss', builtin.lsp_document_symbols, 'Search document symbols')
      map('sW', builtin.lsp_workspace_symbols, 'Search workspace symbols')
      map('fm', builtin.marks, 'Find marks')
    end,
  },
  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = 'v3.x',
    lazy = false,
    dependencies = { 'nvim-lua/plenary.nvim', 'MunifTanjim/nui.nvim', 'nvim-tree/nvim-web-devicons' },
    keys = {
      { '<leader>fb', '<Cmd>Neotree toggle<CR>', desc = 'Toggle file browser' },
    },
  },
}
