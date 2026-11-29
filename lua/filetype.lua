-- Filetype-specific settings.
local filetype_options = {
  sh = { textwidth = 80 },
  markdown = { number = false, spell = true, textwidth = 80, wrap = true },
  wgsl = { textwidth = 80 },
  org = { number = false, textwidth = 80, wrap = true },
  c = { textwidth = 80 },
  cpp = { textwidth = 80 },
  -- .jsx and .tsx are "javascriptreact" and "typescriptreact".
  javascript = { shiftwidth = 2, tabstop = 2, textwidth = 100 },
  javascriptreact = { shiftwidth = 2, tabstop = 2, textwidth = 100 },
  typescript = { shiftwidth = 2, tabstop = 2, textwidth = 100 },
  typescriptreact = { shiftwidth = 2, tabstop = 2, textwidth = 100 },
  python = { textwidth = 80 },
  rust = { foldmethod = "manual", textwidth = 100 },
  lua = { shiftwidth = 2, tabstop = 2, textwidth = 80 },
  yaml = { shiftwidth = 2, tabstop = 2 },
  gitcommit = { bufhidden = "delete" },
  gitrebase = { bufhidden = "delete" },
  gitconfig = { bufhidden = "delete" },
  oil = { number = false },
  -- fff's prompt is too narrow for the completion menu; it covers the results.
  fff_input = { autocomplete = false },
}

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    -- Don't continue comments on Enter; keep auto-wrap and o/O continuation.
    vim.opt_local.formatoptions:remove { "r" }
    local options = filetype_options[args.match]
    if not options then
      return
    end
    for name, value in pairs(options) do
      vim.opt_local[name] = value
    end
  end,
})
