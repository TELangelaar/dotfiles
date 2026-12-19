vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('user_pack', { clear = true }),
  callback = function(event)
    local name, kind = event.data.spec.name, event.data.kind
    if kind ~= 'install' and kind ~= 'update' then
      return
    end

    if name == 'telescope-fzf-native.nvim' and vim.fn.executable('make') == 1 then
      local result = vim.system({ 'make' }, { cwd = event.data.path }):wait()
      if result.code ~= 0 then
        vim.notify('Building telescope-fzf-native failed:\n' .. result.stderr, vim.log.levels.ERROR)
      end
    elseif name == 'nvim-treesitter' and kind == 'update' then
      if not event.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      vim.cmd('TSUpdate')
    end
  end,
})

local function gh(repo, version)
  return { src = 'https://github.com/' .. repo, version = version }
end

vim.pack.add({
  gh('Mofiqul/vscode.nvim'),
  gh('nvim-mini/mini.nvim'),
  gh('folke/which-key.nvim'),
  gh('nvim-tree/nvim-tree.lua'),
  gh('akinsho/toggleterm.nvim'),
  gh('lewis6991/gitsigns.nvim'),

  gh('nvim-lua/plenary.nvim'),
  gh('nvim-telescope/telescope.nvim'),
  gh('nvim-telescope/telescope-fzf-native.nvim'),

  gh('nvim-treesitter/nvim-treesitter', 'main'),

  gh('rafamadriz/friendly-snippets'),
  gh('saghen/blink.cmp', vim.version.range('1.*')),

  gh('neovim/nvim-lspconfig'),
  gh('mason-org/mason.nvim'),
  gh('WhoIsSethDaniel/mason-tool-installer.nvim'),
  gh('seblyng/roslyn.nvim'),
  gh('stevearc/conform.nvim'),
}, { confirm = false })

require('user.plugins.ui')
require('user.plugins.editing')
require('user.plugins.git')
require('user.plugins.telescope')
require('user.plugins.treesitter')
require('user.plugins.completion')
require('user.plugins.lsp')
require('user.plugins.format')
