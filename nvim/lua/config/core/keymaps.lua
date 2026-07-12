vim.g.mapleader = " "

local keymap = vim.keymap

-- netrw
keymap.set("n", "<leader>pv", vim.cmd.Ex)

-- Window Splits
keymap.set("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" }) -- split window vertically
keymap.set("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" }) -- split window horizontally
keymap.set("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" }) -- make split windows equal width & height
keymap.set("n", "<leader>sm", "<C-w>_<C-w>|", { desc = "Maximize the current window" }) -- maximize the current window



