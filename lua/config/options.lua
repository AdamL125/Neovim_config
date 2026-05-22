-- Make :! and :terminal use a login shell so PATH matches your normal terminal
local shell = vim.env.SHELL or "/bin/bash"
vim.opt.shell = shell
vim.opt.shellcmdflag = "-lc" -- run as login shell, loads your PATH
vim.opt.conceallevel = 0
