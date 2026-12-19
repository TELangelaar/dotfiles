local options = {
  backup = false,
  writebackup = false,
  swapfile = false,
  undofile = true,

  clipboard = 'unnamedplus',
  mouse = 'a',
  timeoutlen = 300,
  updatetime = 300,

  ignorecase = true,
  smartcase = true,

  expandtab = true,
  shiftwidth = 2,
  softtabstop = 2,
  tabstop = 2,
  smartindent = true,
  textwidth = 160,
  formatoptions = 'cq',

  number = true,
  relativenumber = true,
  signcolumn = 'yes',
  cursorline = true,
  showmatch = true,
  showmode = false,
  wrap = false,
  scrolloff = 8,
  sidescrolloff = 8,
  splitbelow = true,
  splitright = true,
  pumheight = 10,
  termguicolors = true,
  winborder = 'rounded',

  foldmethod = 'indent',
  foldlevelstart = 99,
}

for name, value in pairs(options) do
  vim.opt[name] = value
end

vim.opt.whichwrap:append('<,>,[,],h,l')

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = true,
  float = { source = true },
})
