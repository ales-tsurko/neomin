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

-- Sorting (sort.nvim)
local sort_mappings = {
  { "s", "", "Sort current line or selection" },
  { "u", " u", "Sort and remove duplicates" },
  { "r", "!", "Sort in reverse" },
  { "n", " n", "Sort numerically" },
  { "i", " i", "Sort case-insensitively" },
}

for _, mapping in ipairs(sort_mappings) do
  local suffix, flags, desc = unpack(mapping)
  local opts = { silent = true, desc = desc }
  vim.keymap.set("n", "<leader>s" .. suffix, function()
    local line = vim.fn.line(".")
    vim.fn.setpos("'<", { 0, line, 1, 0 })
    vim.fn.setpos("'>", { 0, line, math.max(1, #vim.fn.getline(line)), 0 })
    vim.cmd("Sort" .. flags)
  end, opts)
  vim.keymap.set("x", "<leader>s" .. suffix, ":Sort" .. flags .. "<CR>", opts)
end

-- LSP
vim.keymap.set("n", "<leader>cf", function() vim.lsp.buf.format() end, { desc = "Format buffer" })

-- Diagnostics
vim.keymap.set("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Show diagnostics" })
vim.keymap.set("n", "<leader>dq", vim.diagnostic.setqflist, { desc = "Diagnostics quickfix" })
