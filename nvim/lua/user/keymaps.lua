local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

map({ 'n', 'x' }, '<Space>', '<Nop>')
map('i', 'jk', '<Esc>', 'Leave insert mode')

map('n', '<leader>w', '<cmd>w<CR>', 'Save')
map('n', '<leader>q', '<cmd>wqall<CR>', 'Save all and quit')

map('n', '<C-h>', '<C-w>h', 'Window left')
map('n', '<C-j>', '<C-w>j', 'Window down')
map('n', '<C-k>', '<C-w>k', 'Window up')
map('n', '<C-l>', '<C-w>l', 'Window right')

map('n', '<C-d>', '<C-d>zz', 'Half page down')
map('n', '<C-u>', '<C-u>zz', 'Half page up')

map('n', '<S-l>', '<cmd>bnext<CR>', 'Next buffer')
map('n', '<S-h>', '<cmd>bprevious<CR>', 'Previous buffer')

map('n', '<A-j>', '<cmd>m .+1<CR>==', 'Move line down')
map('n', '<A-k>', '<cmd>m .-2<CR>==', 'Move line up')
map('x', '<A-j>', ":m '>+1<CR>gv=gv", 'Move selection down')
map('x', '<A-k>', ":m '<-2<CR>gv=gv", 'Move selection up')
map('x', 'J', ":m '>+1<CR>gv=gv", 'Move selection down')
map('x', 'K', ":m '<-2<CR>gv=gv", 'Move selection up')

map('x', '<', '<gv', 'Indent left')
map('x', '>', '>gv', 'Indent right')
map('x', 'p', 'P', 'Paste without yanking the selection')
map('x', '<C-c>', '"+y', 'Copy to clipboard')

map('n', ',<Space>', '<cmd>nohlsearch<CR>', 'Clear search highlight')
map('n', ',tw', '<cmd>g/./normal gqq<CR>', 'Rewrap every line')
