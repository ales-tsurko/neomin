-- devicons {{{ 
vim.pack.add({
    { src = "https://github.com/nvim-tree/nvim-web-devicons" },
})
-- }}}

-- gitsigns {{{ 
vim.pack.add({
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
})
require("gitsigns").setup()
-- }}}

-- bufferline - buffer tabs with workspace indicators {{{
vim.pack.add({
    { src = "https://github.com/akinsho/bufferline.nvim" },
})

require("bufferline").setup {
    options = {
        diagnostics = "nvim_lsp",
        color_icons = false,
        show_close_icon = false,
        hover = { enabled = true, delay = 50, reveal = { "close" } },
    },
}
-- }}}

-- bufdel - delete buffers without closing windows {{{
vim.pack.add({
    { src = "https://github.com/ojroques/nvim-bufdel" },
})

require("bufdel").setup { quit = false }
-- }}}

-- scope - tabs as workspaces {{{
vim.pack.add({
    { src = "https://github.com/tiagovla/scope.nvim" },
})

require("scope").setup({})
-- }}}

-- fff - fuzzy file and content search {{{
-- Download the prebuilt native binary on install and update.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name ~= "fff" or (kind ~= "install" and kind ~= "update") then
      return
    end
    if not ev.data.active then
      vim.cmd.packadd("fff")
    end
    require("fff.download").download_or_build_binary()
  end,
})

-- Let a file path in a grep query scope the search to that file.
vim.g.fff = {
  grep = { enable_filename_constraint = true },
}

vim.pack.add({
  { src = "https://github.com/dmtrKovalenko/fff" },
})
-- }}}

-- dropbar - IDE-like breadcrumbs {{{
vim.pack.add({
  { src = "https://github.com/Bekaboo/dropbar.nvim" },
})

require("dropbar").setup()
-- }}}

-- vim:tabstop=2 shiftwidth=2 syntax=lua foldmethod=marker foldlevelstart=0
