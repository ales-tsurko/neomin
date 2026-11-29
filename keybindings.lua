-- set the leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Search the word under the cursor without jumping to the next match.
vim.keymap.set("n", "*", ":keepjumps normal! mi*`i<CR>", { desc = "Search word" })

-- Buffers
vim.keymap.set("n", "<C-l>", "<Cmd>BufferLineCycleNext<CR>", { silent = true, desc = "Next buffer" })
vim.keymap.set("n", "<C-h>", "<Cmd>BufferLineCyclePrev<CR>", { silent = true, desc = "Previous buffer" })
vim.keymap.set("n", "<C-t>o", "<Cmd>BufferLineCloseOthers<CR>",
  { silent = true, desc = "Close all but current buffer" })
vim.keymap.set("n", "<C-t>c", "<Cmd>BufDel<CR>", { silent = true, desc = "Close buffer" })
