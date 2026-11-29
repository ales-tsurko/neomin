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

-- vim:tabstop=2 shiftwidth=2 syntax=lua foldmethod=marker foldlevelstart=0
