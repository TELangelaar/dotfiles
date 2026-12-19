require('mini.pairs').setup()

require('mini.surround').setup({
  mappings = {
    add = 'ys',
    delete = 'ds',
    replace = 'cs',
    find = '',
    find_left = '',
    highlight = '',
    suffix_last = '',
    suffix_next = '',
  },
  search_method = 'cover_or_next',
})
vim.keymap.del('x', 'ys')
vim.keymap.set('x', 'S', [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true, desc = 'Surround selection' })
vim.keymap.set('n', 'yss', 'ys_', { remap = true, desc = 'Surround line' })

require('mini.bufremove').setup()
for _, lhs in ipairs({ '<S-d>', '<leader>k' }) do
  vim.keymap.set('n', lhs, function()
    MiniBufremove.delete()
  end, { desc = 'Close buffer' })
end
