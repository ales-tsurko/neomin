-- Search the word under the cursor without jumping to the next match.
vim.keymap.set("n", "*", ":keepjumps normal! mi*`i<CR>", { desc = "Search word" })

-- Buffers
vim.keymap.set("n", "<C-l>", "<Cmd>BufferLineCycleNext<CR>", { silent = true, desc = "Next buffer" })
vim.keymap.set("n", "<C-h>", "<Cmd>BufferLineCyclePrev<CR>", { silent = true, desc = "Previous buffer" })
vim.keymap.set("n", "<C-t>o", "<Cmd>BufferLineCloseOthers<CR>",
  { silent = true, desc = "Close all but current buffer" })
vim.keymap.set("n", "<C-t>c", "<Cmd>BufDel<CR>", { silent = true, desc = "Close buffer" })

-- Multicursors: <C-l> stays Next buffer above (also shadows the default <C-l>
-- multicursor clear), so clearing lives here instead. `gQ` restores if cleared by mistake.
vim.keymap.set("n", "<leader>mc", function()
  local ns = vim.api.nvim_create_namespace("nvim.multicursor")
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
end, { desc = "Clear multicursors" })

-- File search (fff)
vim.keymap.set("n", "<leader>ff", function() require("fff").live_grep() end, { desc = "Grep directory" })
vim.keymap.set("n", "<leader>fo", function() require("fff").find_files() end, { desc = "Open file" })
vim.keymap.set("n", "<leader>fs", function()
  local file = vim.fn.expand("%:.")
  require("fff").live_grep({ query = file ~= "" and file .. " " or nil })
end, { desc = "Grep current buffer" })
vim.keymap.set({ "n", "x" }, "<leader>fw", function() require("fff").live_grep_under_cursor() end,
  { desc = "Grep word or selection" })

-- File browser (oil)
vim.keymap.set({ "n", "i" }, "<A-Tab>", "<Cmd>OilToggle<CR>", { desc = "Toggle file browser" })

-- Terminal (see lib/terminal.lua)
vim.keymap.set({ "n", "i", "t" }, "<C-Esc>", "<Cmd>TerminalToggle<CR>", { desc = "Toggle terminal" })

-- Terminal mode: Esc leaves the shell, Ctrl+h/j/k/l moves between windows.
vim.api.nvim_create_autocmd("TermOpen", {
  callback = function(ev)
    local opts = { buf = ev.buf }
    vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", opts)
    vim.keymap.set("t", "<C-h>", "<Cmd>wincmd h<CR>", opts)
    vim.keymap.set("t", "<C-j>", "<Cmd>wincmd j<CR>", opts)
    vim.keymap.set("t", "<C-k>", "<Cmd>wincmd k<CR>", opts)
    vim.keymap.set("t", "<C-l>", "<Cmd>wincmd l<CR>", opts)
    vim.keymap.set("t", "<C-w>", "<C-\\><C-n><C-w>", opts)
  end,
})

-- Sorting (sort.nvim)
local sort_mappings = {
  { "s", "", "Sort current line or selection" },
  { "u", " u", "Sort and remove duplicates" },
  { "r", "!", "Sort in reverse" },
  { "n", " n", "Sort numerically" },
  { "i", " i", "Sort case-insensitively" },
}

for _, mapping in ipairs(sort_mappings) do
  local suffix = mapping[1]
  local flags = mapping[2]
  local desc = mapping[3]
  local opts = { silent = true, desc = desc }
  vim.keymap.set("n", "<leader>s" .. suffix, function()
    local line = vim.fn.line(".")
    vim.fn.setpos("'<", { 0, line, 1, 0 })
    vim.fn.setpos("'>", { 0, line, math.max(1, #vim.fn.getline(line)), 0 })
    vim.cmd("Sort" .. flags)
  end, opts)
  vim.keymap.set("x", "<leader>s" .. suffix, ":Sort" .. flags .. "<CR>", opts)
end

-- Folds
vim.keymap.set("n", "<C-j>", "zj", { desc = "Next fold" })
vim.keymap.set("n", "<C-k>", "zk", { desc = "Previous fold" })

-- LSP: buffer-local, so the keys only exist where a server is attached.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buf = ev.buf, desc = desc })
    end

    map("K", function() vim.lsp.buf.hover { border = "rounded" } end, "Hover")
    map("<leader>gd", vim.lsp.buf.definition, "Go to definition")
    map("<leader>gi", vim.lsp.buf.implementation, "Go to implementation")
    map("<leader>gr", vim.lsp.buf.references, "Go to references")
    map("<leader>gt", vim.lsp.buf.document_symbol, "Go to symbol")
    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>cf", vim.lsp.buf.format, "Format buffer")
  end,
})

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

-- Git review (diffview+)
vim.keymap.set("n", "<leader>gd", "<Cmd>DiffviewOpen<CR>", { desc = "Review changes" })
vim.keymap.set("n", "<leader>gh", "<Cmd>DiffviewFileHistory %<CR>", { desc = "File history" })

-- Review comments (commands are registered after keybindings load).
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    if vim.fn.exists(":ReviewComment") ~= 2 then
      return
    end
    vim.keymap.set({ "n", "x" }, "<leader>rc", ":ReviewComment<CR>", { desc = "Leave a review comment" })
    vim.keymap.set({ "n", "x" }, "<leader>rr", ":ReviewReply<CR>", { desc = "Reply to a review comment" })
    vim.keymap.set({ "n", "x" }, "<leader>re", ":ReviewEdit<CR>", { desc = "Edit a review comment" })
    vim.keymap.set({ "n", "x" }, "<leader>rd", ":ReviewDelete<CR>", { desc = "Delete a review comment" })
    vim.keymap.set({ "n", "x" }, "<leader>rs", ":ReviewToggleResolve<CR>", { desc = "Resolve or reopen a review thread" })
    vim.keymap.set({ "n", "x" }, "<leader>rf", ":ReviewToggleFold<CR>", { desc = "Expand or fold a review thread" })
    vim.keymap.set("n", "<leader>r]", "<Cmd>ReviewNextUnresolved<CR>", { desc = "Next unresolved review thread" })
    vim.keymap.set("n", "<leader>r[", "<Cmd>ReviewPreviousUnresolved<CR>", { desc = "Previous unresolved review thread" })
    vim.keymap.set("n", "<leader>rt", "<Cmd>ReviewThreads<CR>", { desc = "Browse review comments" })
    vim.keymap.set("n", "<leader>rR", "<Cmd>ReviewRefresh<CR>", { desc = "Refresh review comments" })
    vim.keymap.set("n", "<leader>rv", "<Cmd>ReviewToggle<CR>", { desc = "Toggle inline review comments" })
  end,
})

-- Comments (native, see :help commenting)
-- `gcc` and `gc` are mappings, so the RHS must be remapped.
vim.keymap.set("n", "<C-;>", "gcc", { remap = true, desc = "Toggle comment line" })
vim.keymap.set("x", "<C-;>", "gc", { remap = true, desc = "Toggle comment" })
vim.keymap.set("i", "<D-/>", "<C-o>gcc", { remap = true, desc = "Toggle comment line" })
vim.keymap.set("i", "<C-;>", "<C-o>gcc", { remap = true, desc = "Toggle comment line" })

-- Insert mode, following VS Code's macOS editing bindings.
local function move_line(up)
  pcall(vim.cmd, "move ." .. (up and "-2" or "+1"))
end

-- Keep the cursor on the original line instead of the copy, like VS Code.
local function copy_line(up)
  local cursor = vim.api.nvim_win_get_cursor(0)
  if pcall(vim.cmd, "copy ." .. (up and "-1" or "")) then
    vim.api.nvim_win_set_cursor(0, { cursor[1] + (up and 1 or 0), cursor[2] })
  end
end

-- Lines
vim.keymap.set("i", "<D-CR>", "<C-o>o", { desc = "Insert line below" })
vim.keymap.set("i", "<D-S-CR>", "<C-o>O", { desc = "Insert line above" })
vim.keymap.set("i", "<M-Up>", function() move_line(true) end, { desc = "Move line up" })
vim.keymap.set("i", "<M-Down>", function() move_line(false) end, { desc = "Move line down" })
vim.keymap.set("i", "<M-S-Up>", function() copy_line(true) end, { desc = "Copy line up" })
vim.keymap.set("i", "<M-S-Down>", function() copy_line(false) end, { desc = "Copy line down" })
-- Preserve the unnamed register: VS Code's delete line does not cut.
vim.keymap.set("i", "<D-K>", '<C-o>"_dd', { desc = "Delete line" })
vim.keymap.set("i", "<D-]>", "<C-t>", { desc = "Indent line" })
vim.keymap.set("i", "<D-[>", "<C-d>", { desc = "Outdent line" })

-- Caret movement and deletion
vim.keymap.set("i", "<M-Left>", "<C-Left>", { desc = "Word left" })
vim.keymap.set("i", "<M-Right>", "<C-Right>", { desc = "Word right" })
vim.keymap.set("i", "<D-Left>", "<Home>", { desc = "Line start" })
vim.keymap.set("i", "<D-Right>", "<End>", { desc = "Line end" })
vim.keymap.set("i", "<D-Up>", "<C-Home>", { desc = "File start" })
vim.keymap.set("i", "<D-Down>", "<C-End>", { desc = "File end" })
vim.keymap.set("i", "<M-BS>", "<C-w>", { desc = "Delete word left" })
vim.keymap.set("i", "<M-Del>", '<C-o>"_dw', { desc = "Delete word right" })
vim.keymap.set("i", "<D-BS>", "<C-u>", { desc = "Delete to line start" })
vim.keymap.set("i", "<D-Del>", '<C-o>"_D', { desc = "Delete to line end" })
vim.keymap.set("i", "<D-z>", "<C-o>u", { desc = "Undo" })
vim.keymap.set("i", "<D-Z>", "<C-o><C-r>", { desc = "Redo" })

-- View
vim.keymap.set("i", "<M-z>", function() vim.wo.wrap = not vim.wo.wrap end, { desc = "Toggle word wrap" })

-- Language features (rich languages editing)
vim.keymap.set("i", "<D-S-Space>", function() vim.lsp.buf.signature_help() end, { desc = "Parameter hints" })
vim.keymap.set("i", "<D-.>", function() vim.lsp.buf.code_action() end, { desc = "Quick fix" })
vim.keymap.set("i", "<M-S-f>", function() vim.lsp.buf.format() end, { desc = "Format document" })

-- Help
vim.keymap.set("n", "<leader>?", function()
  require("which-key").show({ global = false })
end, { noremap = true, silent = true, desc = "Buffer Local Keymaps (which-key)" })
