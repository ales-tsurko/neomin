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

-- Markdown (render-markdown)
vim.keymap.set("n", "<leader>tm", "<Cmd>RenderMarkdown toggle<CR>", { desc = "Toggle markdown rendering" })

-- Git (gitsigns)
local function nav_hunk(key, direction)
  if vim.wo.diff then
    vim.cmd.normal { key, bang = true }
  else
    require("gitsigns").nav_hunk(direction)
  end
end

vim.keymap.set("n", "]c", function() nav_hunk("]c", "next") end, { desc = "Next hunk" })
vim.keymap.set("n", "[c", function() nav_hunk("[c", "prev") end, { desc = "Previous hunk" })

-- Use `:` so a visual selection passes its line range to the command.
vim.keymap.set({ "n", "x" }, "<leader>hs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk" })
vim.keymap.set({ "n", "x" }, "<leader>hr", ":Gitsigns reset_hunk<CR>", { desc = "Reset hunk" })
vim.keymap.set("n", "<leader>hS", "<Cmd>Gitsigns stage_buffer<CR>", { desc = "Stage buffer" })
vim.keymap.set("n", "<leader>hR", "<Cmd>Gitsigns reset_buffer<CR>", { desc = "Reset buffer" })
vim.keymap.set("n", "<leader>hp", "<Cmd>Gitsigns preview_hunk<CR>", { desc = "Preview hunk" })
vim.keymap.set("n", "<leader>hi", "<Cmd>Gitsigns preview_hunk_inline<CR>", { desc = "Preview hunk inline" })
vim.keymap.set("n", "<leader>hb", function() require("gitsigns").blame_line { full = true } end,
  { desc = "Blame line" })
vim.keymap.set("n", "<leader>hd", "<Cmd>Gitsigns diffthis<CR>", { desc = "Diff against index" })
vim.keymap.set("n", "<leader>hD", "<Cmd>Gitsigns diffthis ~<CR>", { desc = "Diff against last commit" })
vim.keymap.set("n", "<leader>hq", "<Cmd>Gitsigns setqflist<CR>", { desc = "Hunks to quickfix" })
vim.keymap.set("n", "<leader>hQ", "<Cmd>Gitsigns setqflist all<CR>", { desc = "Repository hunks to quickfix" })
vim.keymap.set("n", "<leader>tb", "<Cmd>Gitsigns toggle_current_line_blame<CR>", { desc = "Toggle line blame" })
vim.keymap.set("n", "<leader>tw", "<Cmd>Gitsigns toggle_word_diff<CR>", { desc = "Toggle word diff" })
vim.keymap.set({ "o", "x" }, "ih", "<Cmd>Gitsigns select_hunk<CR>", { desc = "Select hunk" })

-- Comments (native, see :help commenting)
-- `gcc` and `gc` are mappings, so the RHS must be remapped.
vim.keymap.set("n", "<C-;>", "gcc", { remap = true, desc = "Toggle comment line" })
vim.keymap.set("x", "<C-;>", "gc", { remap = true, desc = "Toggle comment" })
vim.keymap.set("i", "<D-/>", "<C-o>gcc", { remap = true, desc = "Toggle comment line" })
vim.keymap.set("i", "<C-;>", "<C-o>gcc", { remap = true, desc = "Toggle comment line" })

-- Help
vim.keymap.set("n", "<leader>?", function()
  require("which-key").show({ global = false })
end, { noremap = true, silent = true, desc = "Buffer Local Keymaps (which-key)" })

-- orgmode applies its mappings during setup, so they cannot use vim.keymap.set.
return {
  orgmode = {
    org_priority_up = "<S-UP>",
    org_priority_down = "<S-DOWN>",
    org_todo = "<S-RIGHT>",
    org_todo_prev = "<S-LEFT>",
    org_open_at_point = "<CR>",
    org_do_promote = "<A-LEFT>",
    org_do_demote = "<A-RIGHT>",
    org_promote_subtree = "<A-S-LEFT>",
    org_demote_subtree = "<A-S-RIGHT>",
    org_move_subtree_up = "<M-UP>",
    org_move_subtree_down = "<M-DOWN>",
  },
}
