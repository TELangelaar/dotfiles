local function needs(tool, command)
  return {
    tool,
    condition = function()
      return vim.fn.executable(command) == 1
    end,
  }
end

require('mason').setup()
require('mason-tool-installer').setup({
  ensure_installed = {
    'lua-language-server',
    'stylua',
    'rust-analyzer',
    'ruff',
    needs('basedpyright', vim.fn.has('win32') == 1 and 'python' or 'python3'),
    needs('gopls', 'go'),
    needs('goimports', 'go'),
    needs('vtsls', 'npm'),
    needs('prettier', 'npm'),
    needs('roslyn-language-server', 'dotnet'),
  },
})

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    },
  },
})
vim.lsp.config('basedpyright', {
  settings = { basedpyright = { analysis = { typeCheckingMode = 'standard' } } },
})
vim.lsp.enable({ 'lua_ls', 'rust_analyzer', 'basedpyright', 'ruff', 'gopls', 'vtsls' })

require('roslyn').setup({})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user_lsp', { clear = true }),
  callback = function(event)
    local function map(lhs, rhs, desc, mode)
      vim.keymap.set(mode or 'n', lhs, rhs, { buffer = event.buf, nowait = true, desc = desc })
    end
    local telescope = require('telescope.builtin')

    map('gd', telescope.lsp_definitions, 'Go to definition')
    map('gD', vim.lsp.buf.declaration, 'Go to declaration')
    map('gi', telescope.lsp_implementations, 'Go to implementation')
    map('go', telescope.lsp_type_definitions, 'Go to type definition')
    map('gr', telescope.lsp_references, 'References')
    map('gs', vim.lsp.buf.signature_help, 'Signature help')
    map('gl', vim.diagnostic.open_float, 'Show diagnostic')
    map('<F2>', vim.lsp.buf.rename, 'Rename')
    map('<leader>ca', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })
    map('<leader>ch', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
    end, 'Toggle inlay hints')
  end,
})
