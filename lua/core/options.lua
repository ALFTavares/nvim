local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"

opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true

opt.splitright = true
opt.splitbelow = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.undofile = true
opt.scrolloff = 8

-- Map .mdx files to the markdown.mdx filetype (marksman's lspconfig lists it)
vim.filetype.add({ extension = { mdx = "markdown.mdx" } })

-- Perl provider off: Neovim::Ext isn't packaged in the repos or the AUR
vim.g.loaded_perl_provider = 0
