local opt = vim.opt

opt.scrolljump = 5
opt.scrolloff = 5
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevelstart = 99
opt.updatetime = 250
opt.timeoutlen = 400
opt.cursorline = true
opt.inccommand = "split"
opt.breakindent = true

opt.wildignore:append "*DS_Store*"

opt.mouse = "a"
opt.number = true
opt.signcolumn = "yes"
opt.showmatch = true
opt.linebreak = true
opt.showbreak = "↳ "
-- Show trailing whitespace and non-breaking spaces, not tabs
opt.list = true
opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" }
opt.shortmess:append "c"
opt.diffopt:append "vertical"
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.winborder = "double" -- floating windows: hover, signature help, diagnostics…

-- Full diagnostic message below the cursor line only
vim.diagnostic.config { virtual_lines = { current_line = true }, severity_sort = true }

-- Indentation: 2 spaces
opt.smartindent = true
opt.expandtab = true
opt.shiftround = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2

-- ripgrep as grepprg
if vim.fn.executable "rg" == 1 then
  opt.grepprg = "rg --vimgrep --no-heading --hidden"
  opt.grepformat = { "%f:%l:%c:%m", "%f:%l:%m" }
end

opt.errorformat:append {
  "%f:\\ line\\ %l\\,\\ col\\ %c\\,\\ %trror\\ -\\ %m",
  "%f:\\ line\\ %l\\,\\ col\\ %c\\,\\ %tarning\\ -\\ %m",
}

-- HTML indent settings
vim.g.html_indent_script1 = "inc"
vim.g.html_indent_style1 = "inc"
vim.g.html_indent_inctags = "html,body,head,tbody,p,li,dd,dt,h1,h2,h3,h4,h5,h6,blockquote,section"

vim.g.python3_host_prog = vim.fn.exepath "python3"

-- oil.nvim replaces netrw
vim.g.loaded_netrwPlugin = 1
