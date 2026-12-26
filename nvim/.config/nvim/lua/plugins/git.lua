return {
  'tpope/vim-fugitive',
  'tpope/vim-rhubarb',
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      on_attach = function(bufnr)
        local gs = require('gitsigns')
        local function map(mode, keys, action, desc)
          vim.keymap.set(mode, keys, action, { buf = bufnr, desc = 'Git: ' .. desc })
        end

        local function navigate(keys, direction)
          map('n', keys, function()
            if vim.wo.diff then
              vim.cmd.normal({ keys, bang = true })
            else
              gs.nav_hunk(direction)
            end
          end, 'Jump to ' .. direction .. ' change')
        end
        navigate(']c', 'next')
        navigate('[c', 'prev')

        map('v', '<leader>hs', function()
          gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
        end, 'Stage selection')
        map('v', '<leader>hr', function()
          gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
        end, 'Reset selection')
        map('n', '<leader>hs', gs.stage_hunk, 'Stage hunk')
        map('n', '<leader>hr', gs.reset_hunk, 'Reset hunk')
        map('n', '<leader>hS', gs.stage_buffer, 'Stage buffer')
        map('n', '<leader>hu', gs.stage_hunk, 'Unstage hunk')
        map('n', '<leader>hR', gs.reset_buffer, 'Reset buffer')
        map('n', '<leader>hp', gs.preview_hunk, 'Preview hunk')
        map('n', '<leader>hb', gs.blame_line, 'Blame line')
        map('n', '<leader>hd', gs.diffthis, 'Diff against index')
        map('n', '<leader>hD', function()
          gs.diffthis('@')
        end, 'Diff against last commit')
        map('n', '<leader>tb', gs.toggle_current_line_blame, 'Toggle line blame')
        map('n', '<leader>tD', gs.preview_hunk_inline, 'Preview hunk inline')
      end,
    },
  },
}
