local function attach_keymaps(bufnr, client)
  local telescope = require('telescope.builtin')
  local function map(keys, action, desc)
    vim.keymap.set('n', keys, action, { buf = bufnr, desc = 'LSP: ' .. desc })
  end

  map('<leader>rn', vim.lsp.buf.rename, 'Rename')
  map('<leader>ca', vim.lsp.buf.code_action, 'Code action')
  map('gd', vim.lsp.buf.definition, 'Go to definition')
  map('gD', vim.lsp.buf.declaration, 'Go to declaration')
  map('grr', telescope.lsp_references, 'Find references')
  map('gI', vim.lsp.buf.implementation, 'Go to implementation')
  map('<leader>D', vim.lsp.buf.type_definition, 'Go to type definition')
  map('<leader>ds', telescope.lsp_document_symbols, 'Document symbols')
  map('<leader>ws', telescope.lsp_dynamic_workspace_symbols, 'Workspace symbols')
  map('K', function()
    vim.lsp.buf.hover({ border = 'rounded' })
  end, 'Hover documentation')
  map('<C-k>', vim.lsp.buf.signature_help, 'Signature help')
  map('<leader>wa', vim.lsp.buf.add_workspace_folder, 'Add workspace folder')
  map('<leader>wr', vim.lsp.buf.remove_workspace_folder, 'Remove workspace folder')
  map('<leader>wl', function()
    vim.print(vim.lsp.buf.list_workspace_folders())
  end, 'List workspace folders')

  if client:supports_method('textDocument/inlayHint', bufnr) then
    map('<leader>th', function()
      local filter = { bufnr = bufnr }
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
    end, 'Toggle inlay hints')
  end
end

local highlight_method = 'textDocument/documentHighlight'

local function attach_highlights(bufnr, group)
  if #vim.api.nvim_get_autocmds({ group = group, buf = bufnr }) > 0 then
    return
  end

  vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
    group = group,
    buf = bufnr,
    callback = vim.lsp.buf.document_highlight,
  })
  vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
    group = group,
    buf = bufnr,
    callback = vim.lsp.buf.clear_references,
  })
  vim.api.nvim_create_autocmd('LspDetach', {
    group = group,
    buf = bufnr,
    callback = function(event)
      -- LspDetach fires before the departing client leaves the buffer.
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr, method = highlight_method })) do
        if client.id ~= event.data.client_id then
          return
        end
      end
      vim.lsp.util.buf_clear_references(bufnr)
      vim.api.nvim_clear_autocmds({ group = group, buf = bufnr })
    end,
  })
end

local function setup_diagnostics()
  local severity = vim.diagnostic.severity
  vim.diagnostic.config({
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = severity.ERROR },
    signs = vim.g.have_nerd_font and {
      text = {
        [severity.ERROR] = '󰅚 ',
        [severity.WARN] = '󰀪 ',
        [severity.INFO] = '󰋽 ',
        [severity.HINT] = '󰌶 ',
      },
    } or {},
    virtual_text = { source = 'if_many', spacing = 2 },
    jump = {
      on_jump = function(diagnostic, bufnr)
        if diagnostic then
          vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
        end
      end,
    },
  })
  vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic' })
  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostics list' })
end

return {
  'mason-org/mason-lspconfig.nvim',
  dependencies = {
    { 'mason-org/mason.nvim', opts = {} },
    'neovim/nvim-lspconfig',
    'hrsh7th/cmp-nvim-lsp',
    { 'j-hui/fidget.nvim', opts = {} },
  },
  config = function()
    setup_diagnostics()
    local highlights = vim.api.nvim_create_augroup('LspReferenceHighlights', { clear = true })
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('LspKeymaps', { clear = true }),
      callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if not client then
          return
        end
        attach_keymaps(event.buf, client)
        if client:supports_method(highlight_method, event.buf) then
          attach_highlights(event.buf, highlights)
        end
      end,
    })

    vim.lsp.config('*', {
      capabilities = require('cmp_nvim_lsp').default_capabilities(),
    })
    vim.lsp.config('lua_ls', {
      settings = { Lua = { completion = { callSnippet = 'Replace' } } },
    })

    -- Install tools manually with :Mason. Keep StyLua available as a CLI only.
    require('mason-lspconfig').setup({
      automatic_enable = {
        'astro',
        'clangd',
        'gopls',
        'lua_ls',
        'rust_analyzer',
        'svelte',
        'terraformls',
        'tinymist',
        'ts_ls',
        'zls',
      },
    })
  end,
}
