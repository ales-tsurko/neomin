-- onedark - default colorscheme {{{
vim.pack.add({
  { src = "https://github.com/navarasu/onedark.nvim" },
})

require("onedark").setup()
require("onedark").load()
-- }}}

-- vim:tabstop=2 shiftwidth=2 syntax=lua foldmethod=marker foldlevelstart=0
