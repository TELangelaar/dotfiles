local conform = require('conform')

local formatters_by_ft = {
  lua = { 'stylua' },
  python = { 'ruff_organize_imports', 'ruff_format' },
  rust = { 'rustfmt' },
  go = { 'goimports' },
  cs = {},
}
for _, filetype in ipairs({ 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }) do
  formatters_by_ft[filetype] = { 'prettier' }
end

conform.setup({
  formatters_by_ft = formatters_by_ft,
  formatters = { prettier = { require_cwd = true } },
  default_format_opts = { lsp_format = 'fallback' },
  format_on_save = function(buf)
    if formatters_by_ft[vim.bo[buf].filetype] then
      return { timeout_ms = 2000 }
    end
  end,
})

vim.keymap.set({ 'n', 'x' }, '<F3>', function()
  conform.format({ async = true })
end, { desc = 'Format' })
