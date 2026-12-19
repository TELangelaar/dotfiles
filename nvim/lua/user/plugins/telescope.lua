local telescope = require('telescope')
local actions = require('telescope.actions')
local builtin = require('telescope.builtin')

telescope.setup({
  defaults = {
    path_display = { 'smart' },
    mappings = {
      i = {
        ['<C-j>'] = actions.move_selection_next,
        ['<C-k>'] = actions.move_selection_previous,
        ['<C-n>'] = actions.cycle_history_next,
        ['<C-p>'] = actions.cycle_history_prev,
        ['<C-y>'] = actions.select_vertical,
      },
      n = {
        ['<C-y>'] = actions.select_vertical,
      },
    },
  },
})
pcall(telescope.load_extension, 'fzf')

local function map(lhs, rhs, desc)
  vim.keymap.set('n', lhs, rhs, { desc = desc })
end
map('<leader>ff', builtin.find_files, 'Files')
map('<leader>fg', builtin.live_grep, 'Text in project')
map('<leader>fb', builtin.buffers, 'Open buffers')
map('<leader>fh', builtin.help_tags, 'Help')
map('<leader>fk', builtin.keymaps, 'Keymaps')
map('<leader>fd', builtin.diagnostics, 'Diagnostics')
map('<leader>fr', builtin.resume, 'Resume last search')
