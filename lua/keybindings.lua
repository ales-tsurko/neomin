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

-- File search (fff)
vim.keymap.set("n", "<leader>ff", function() require("fff").live_grep() end, { desc = "Grep directory" })
vim.keymap.set("n", "<leader>fo", function() require("fff").find_files() end, { desc = "Open file" })
vim.keymap.set("n", "<leader>fs", function()
  local file = vim.fn.expand("%:.")
  require("fff").live_grep({ query = file ~= "" and file .. " " or nil })
end, { desc = "Grep current buffer" })
vim.keymap.set({ "n", "x" }, "<leader>fw", function() require("fff").live_grep_under_cursor() end,
  { desc = "Grep word or selection" })
