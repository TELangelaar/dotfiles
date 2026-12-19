vim.cmd.colorscheme('vscode')

require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
require('mini.statusline').setup()

require('which-key').setup({
  spec = {
    { '<leader>c', group = 'Code' },
    { '<leader>f', group = 'Find' },
    { '<leader>h', group = 'Git hunk' },
  },
})

require('nvim-tree').setup({
  update_focused_file = { enable = true, update_root = { enable = true } },
  diagnostics = { enable = true, show_on_dirs = true },
  renderer = { root_folder_label = ':t' },
  on_attach = function(buf)
    local api = require('nvim-tree.api')
    api.config.mappings.default_on_attach(buf)
    local function map(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = buf, nowait = true, desc = desc })
    end
    map('l', api.node.open.edit, 'Open')
    map('h', api.node.navigate.parent_close, 'Close folder')
    map('v', api.node.open.vertical, 'Open in vertical split')
  end,
})
vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeToggle<CR>', { desc = 'File explorer' })

require('toggleterm').setup({ direction = 'float', start_in_insert = true })
vim.keymap.set('n', '<leader>t', '<cmd>ToggleTerm<CR>', { desc = 'Terminal' })

vim.api.nvim_create_autocmd('TermOpen', {
  group = vim.api.nvim_create_augroup('user_terminal', { clear = true }),
  pattern = 'term://*toggleterm#*',
  callback = function(event)
    local function map(lhs, rhs)
      vim.keymap.set('t', lhs, rhs, { buffer = event.buf })
    end
    map('<Esc>', [[<C-\><C-n>]])
    map('jk', [[<C-\><C-n>]])
    for _, direction in ipairs({ 'h', 'j', 'k', 'l' }) do
      map('<C-' .. direction .. '>', [[<C-\><C-n><C-w>]] .. direction)
    end
  end,
})
