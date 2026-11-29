-- Native autocomplete driven by 'complete' sources:
-- o = LSP (default omnifunc), . = current buffer, w/b = other windows/buffers.
vim.opt.autocomplete = true
vim.opt.complete = "o,.^9,w^5,b^5"
vim.opt.completeopt = { "menuone", "popup", "preinsert" }
vim.opt.infercase = true -- Required for preinsert with 'ignorecase'
vim.opt.pumborder = "single"
vim.opt.pummaxwidth = 50

-- Command-line autocompletion
vim.opt.wildmode = "noselect:lastused,full"
vim.opt.wildoptions = "pum,fuzzy"

vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = { ":", "/", "?" },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

-- "o" in 'complete' drives LSP completion. Enabling it adds documentation,
-- snippet expansion and text edits when an item is accepted.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    vim.lsp.completion.enable(true, args.data.client_id, args.buf)
  end,
})

-- Jump through snippets on Tab first, otherwise move through the completion menu.
local function tab_or_pum(direction, pum_key, fallback)
  return function()
    if vim.snippet.active({ direction = direction }) then
      return ("<Cmd>lua vim.snippet.jump(%d)<CR>"):format(direction)
    elseif vim.fn.pumvisible() == 1 then
      return pum_key
    end
    return fallback
  end
end

vim.keymap.set({ "i", "s" }, "<Tab>", tab_or_pum(1, "<C-n>", "<Tab>"),
  { expr = true, silent = true, desc = "Next completion or snippet" })
vim.keymap.set({ "i", "s" }, "<S-Tab>", tab_or_pum(-1, "<C-p>", "<S-Tab>"),
  { expr = true, silent = true, desc = "Previous completion or snippet" })

-- Confirm only when an item is selected; otherwise Enter is a newline.
vim.keymap.set("i", "<CR>", function()
  return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<C-y>" or "<CR>"
end, { expr = true, desc = "Accept completion" })
