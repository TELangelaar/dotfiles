local parsers = {
  'bash',
  'c',
  'c_sharp',
  'css',
  'diff',
  'fish',
  'go',
  'gomod',
  'gosum',
  'html',
  'javascript',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'razor',
  'regex',
  'rust',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
}

if vim.fn.executable('tree-sitter') == 1 then
  require('nvim-treesitter').install(parsers)
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user_treesitter', { clear = true }),
  callback = function(event)
    local language = vim.treesitter.language.get_lang(event.match)
    if not language or not vim.treesitter.language.add(language) then
      return
    end
    vim.treesitter.start(event.buf, language)
    if language ~= 'yaml' and vim.treesitter.query.get(language, 'indents') then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
