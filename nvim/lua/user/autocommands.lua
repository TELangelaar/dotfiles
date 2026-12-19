local group = vim.api.nvim_create_augroup('user', { clear = true })

local function on(events, pattern, callback)
  vim.api.nvim_create_autocmd(events, { group = group, pattern = pattern, callback = callback })
end

on({ 'BufEnter', 'FocusGained', 'InsertLeave', 'WinEnter' }, '*', function()
  if vim.wo.number and vim.api.nvim_get_mode().mode ~= 'i' then
    vim.wo.relativenumber = true
  end
end)

on({ 'BufLeave', 'FocusLost', 'InsertEnter', 'WinLeave' }, '*', function()
  if vim.wo.number then
    vim.wo.relativenumber = false
  end
end)

on('InsertEnter', '*', function()
  vim.cmd('normal! zz')
end)

on('TextYankPost', '*', function()
  vim.hl.on_yank()
end)

local keep_trailing_whitespace = { markdown = true, diff = true }
on('BufWritePre', '*', function(event)
  if keep_trailing_whitespace[vim.bo[event.buf].filetype] or vim.bo[event.buf].binary then
    return
  end
  local view = vim.fn.winsaveview()
  vim.cmd([[keeppatterns %s/\s\+$//e]])
  vim.fn.winrestview(view)
end)

on('FileType', 'cs', function()
  vim.bo.shiftwidth = 4
  vim.bo.softtabstop = 4
  vim.bo.tabstop = 4
end)

on('BufNewFile', { '*.sh', '*.py', '*.c', '*.html' }, function(event)
  local template =
    vim.fs.joinpath(vim.fn.stdpath('config'), 'templates', 'skeleton.' .. vim.fn.fnamemodify(event.file, ':e'))
  vim.api.nvim_buf_set_lines(event.buf, 0, -1, false, vim.fn.readfile(template))
end)

local function highlight_overlength()
  vim.api.nvim_set_hl(0, 'OverLength', { bg = '#592929' })
end
highlight_overlength()
on('ColorScheme', '*', highlight_overlength)
on('BufWinEnter', '*', function(event)
  vim.cmd(vim.bo[event.buf].buftype == '' and [[match OverLength /\%161v.*/]] or 'match none')
end)
