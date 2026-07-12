-- vim.cmd("let g:netrw_liststyle = 3")

-- line numbers
vim.opt.relativenumber = true
vim.opt.number = true


-- vim.opt.winblend = 30

-- tab spacing
vim.opt.tabstop = 3
vim.opt.softtabstop = 3
vim.opt.shiftwidth = 3
vim.opt.smartindent = true

-- search settings
vim.opt.ignorecase = true -- ignore case when searching
vim.opt.smartcase = true -- if you include mixed case in your search, assumes you want case-sensitive


-- split windows
vim.opt.splitright = true -- split vertical window to the right
vim.opt.splitbelow = true -- split horizontal window to the bottom

-- remove the default status bar because lualine is installed 
-- vim.opt.laststatus = 3  -- global statusline
-- vim.opt.showmode = false  -- hide the -- INSERT -- text, lualine shows mode


vim.opt.scrolloff = 4
