local function map_textobjects(bufnr, captures, undo)
  local select_object = require('nvim-treesitter-textobjects.select').select_textobject
  local move = require('nvim-treesitter-textobjects.move')
  local swap = require('nvim-treesitter-textobjects.swap')

  -- Leave filetype motions intact when the language has no matching capture.
  local function map(modes, keys, action, capture, desc)
    if vim.list_contains(captures, capture) then
      vim.keymap.set(modes, keys, function()
        action('@' .. capture)
      end, { buf = bufnr, desc = desc })
      for _, mode in ipairs(modes) do
        undo[#undo + 1] = ('silent! %sunmap <buffer> %s'):format(mode, keys)
      end
    end
  end

  for key, name in pairs({ a = 'parameter', f = 'function', c = 'class' }) do
    map({ 'x', 'o' }, 'a' .. key, select_object, name .. '.outer', 'Around ' .. name)
    map({ 'x', 'o' }, 'i' .. key, select_object, name .. '.inner', 'Inside ' .. name)
  end

  local modes = { 'n', 'x', 'o' }
  map(modes, ']m', move.goto_next_start, 'function.outer', 'Next function')
  map(modes, '[m', move.goto_previous_start, 'function.outer', 'Previous function')
  map(modes, ']M', move.goto_next_end, 'function.outer', 'Next end of function')
  map(modes, '[M', move.goto_previous_end, 'function.outer', 'Previous end of function')
  map(modes, ']]', move.goto_next_start, 'class.outer', 'Next class')
  map(modes, '[[', move.goto_previous_start, 'class.outer', 'Previous class')
  map(modes, '][', move.goto_next_end, 'class.outer', 'Next end of class')
  map(modes, '[]', move.goto_previous_end, 'class.outer', 'Previous end of class')
  map({ 'n' }, '<leader>a', swap.swap_next, 'parameter.inner', 'Swap with next parameter')
  map({ 'n' }, '<leader>A', swap.swap_previous, 'parameter.inner', 'Swap with previous parameter')
end

return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    -- Install missing parsers once with :TSInstall go tsx rust python typst
    -- :TSUpdate only updates parsers that are already installed.
    build = ':TSUpdate',
    config = function()
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('Treesitter', { clear = true }),
        callback = function(event)
          local parser = vim.treesitter.get_parser(event.buf)
          if not parser then
            return
          end
          -- Undo our additions alongside the ftplugin if the buffer changes filetype.
          local undo = { vim.b[event.buf].undo_ftplugin or '' }
          if not vim.b[event.buf].ts_highlight then
            vim.treesitter.start(event.buf)
            undo[#undo + 1] = 'call v:lua.vim.treesitter.stop()'
          end
          local query = vim.treesitter.query.get(parser:lang(), 'textobjects')
          if query then
            map_textobjects(event.buf, query.captures, undo)
          end
          vim.b[event.buf].undo_ftplugin = table.concat(undo, '\n')
        end,
      })
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    opts = { select = { lookahead = true }, move = { set_jumps = true } },
  },
  { 'windwp/nvim-ts-autotag', opts = {} },
}
