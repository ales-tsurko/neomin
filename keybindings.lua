-- set the leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Search the word under the cursor without jumping to the next match.
vim.keymap.set("n", "*", ":keepjumps normal! mi*`i<CR>", { desc = "Search word" })
