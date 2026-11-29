-- Apply multiple options in one call.
local function set_options(options)
  for name, value in pairs(options) do
    vim.opt[name] = value
  end
end

-- Indentation {{{
set_options {
  expandtab = true,   -- Use spaces instead of tabs
  shiftwidth = 4,     -- Spaces used by < and > and auto-indent
  tabstop = 4,        -- Columns a tab character occupies
  smartindent = true, -- Smarter auto-indenting for code
}
-- }}}

-- Editing {{{
set_options {
  spelllang = "en_us,ru_ru", -- Spell-check languages
  fixendofline = false,      -- Don't add a newline at end of file
}
-- }}}

-- Search {{{
set_options {
  ignorecase = true, -- Ignore case unless the pattern has uppercase
  smartcase = true,  -- Case-sensitive if the pattern has uppercase
  showmatch = true,  -- Briefly jump to the matching bracket
}

-- Search the word under the cursor without jumping to the next match.
vim.keymap.set("n", "*", ":keepjumps normal! mi*`i<CR>", { desc = "Search word" })
-- }}}

-- Completion {{{
set_options {
  completeopt = { "menuone", "preview" },
  wildmode = "longest:full,full",
}
-- }}}

-- Appearance {{{
set_options {
  termguicolors = true, -- Enable 24-bit RGB colors
  background = "light",
  cursorline = true,    -- Highlight the current line
  number = true,
  laststatus = 3,       -- One global status line
  signcolumn = "yes:2", -- Always show the sign column, two cells wide
  foldnestmax = 3,
  conceallevel = 2,
  fillchars = "eob: ",
  winblend = 10,        -- Floating window transparency
  colorcolumn = "+1",   -- Highlight the column after 'textwidth'
  statuscolumn = "%s%=%T%l   %T", -- Line number with extra space after it
  -- Use the colorscheme's cursor color in terminals as well as GUI clients.
  guicursor = "n-v-c-sm:block-Cursor/lCursor,i-ci-ve:ver25-Cursor/lCursor,r-cr-o:hor20-Cursor/lCursor,t:block-blinkon500-blinkoff500-TermCursor",
  guifont = "VictorMono Nerd Font Mono:h12",
}
-- }}}

-- Windows and scrolling {{{
set_options {
  wrap = false,                 -- Don't wrap long lines
  scrolloff = 999,              -- Keep the cursor line centered
  splitbelow = true,            -- Put new horizontal splits below the current one
  splitright = true,            -- Put new vertical splits to the right
  splitkeep = "screen",         -- Keep text on screen when splitting
  viewoptions = "folds,cursor", -- Save folds and cursor position in views
}
-- }}}

-- Mouse {{{
set_options {
  mouse = "a", -- Enable mouse in all modes
  mousemoveevent = true,
  mousescroll = "ver:1,hor:1",
}
-- }}}

-- Performance {{{
set_options {
  updatetime = 300, -- Faster diagnostics and CursorHold
}
-- }}}

-- Bundled plugins to disable {{{
local disabled_builtin_plugins = {
  "gzip",
  "zip",
  "zipPlugin",
  "tar",
  "tarPlugin",
  "matchit",
}

for _, plugin in ipairs(disabled_builtin_plugins) do
  vim.g["loaded_" .. plugin] = 1
end
-- }}}

-- vim: tabstop=2 shiftwidth=2 expandtab syntax=lua foldmethod=marker foldlevelstart=1
