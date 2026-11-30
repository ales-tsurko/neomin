-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Apply multiple options in one call.
local function set_options(options)
  for name, value in pairs(options) do
    vim.opt[name] = value
  end
end

-- Indentation
set_options {
  expandtab = true,   -- Use spaces instead of tabs
  shiftwidth = 4,     -- Spaces used by < and > and auto-indent
  tabstop = 4,        -- Columns a tab character occupies
  smartindent = true, -- Smarter auto-indenting for code
}

-- Editing
set_options {
  spelllang = "en_us,ru_ru", -- Spell-check languages
  fixendofline = false,      -- Don't add a newline at end of file
  clipboard = "unnamedplus", -- Use the system clipboard
  undofile = true,           -- Persistent undo
}

-- Search
set_options {
  ignorecase = true, -- Ignore case unless the pattern has uppercase
  smartcase = true,  -- Case-sensitive if the pattern has uppercase
  showmatch = true,  -- Briefly jump to the matching bracket
}

-- Completion (the popup UI itself lives in lua/lib/completion.lua)
set_options {
  autocomplete = true,        -- Native completion while typing in insert mode
  complete = "o,.^9,w^5,b^5", -- LSP, current buffer, windows, other buffers
  -- 'autocomplete' implies noselect, but LSP completion inserts the first match while typing.
  completeopt = { "menuone", "popup", "fuzzy", "noselect" },
  infercase = true, -- Adjust completion case to the typed text
  pumborder = "solid",
  pumblend = 0, -- Opaque completion menu
  wildmode = "noselect:lastused,full",
  wildoptions = "pum,fuzzy",
}

-- Appearance
set_options {
  termguicolors = true, -- Enable 24-bit RGB colors
  cursorline = true,    -- Highlight the current line
  number = true,
  laststatus = 3,       -- One global status line
  signcolumn = "yes:2", -- Always show the sign column, two cells wide
  foldnestmax = 3,
  conceallevel = 2,
  fillchars = "eob: ",
  showmode = false,     -- The statusline already shows the mode
  winblend = 10,        -- Floating window transparency
  colorcolumn = "+1",   -- Highlight the column after 'textwidth'
  statuscolumn = "%s%=%T%l   %T", -- Line number with extra space after it
  -- Use the colorscheme's cursor color in terminals as well as GUI clients.
  guicursor = "n-v-c-sm:block-Cursor/lCursor,i-ci-ve:ver25-Cursor/lCursor,r-cr-o:hor20-Cursor/lCursor,t:block-blinkon500-blinkoff500-TermCursor",
  guifont = "VictorMono Nerd Font Mono:h12",
}

-- Windows and scrolling
set_options {
  wrap = false,                 -- Don't wrap long lines
  scrolloff = 999,              -- Keep the cursor line centered
  splitbelow = true,            -- Put new horizontal splits below the current one
  splitright = true,            -- Put new vertical splits to the right
  splitkeep = "screen",         -- Keep text on screen when splitting
  viewoptions = "folds,cursor", -- Save folds and cursor position in views
}

-- Mouse
set_options {
  mouse = "a", -- Enable mouse in all modes
  mousemoveevent = true,
  mousescroll = "ver:1,hor:1",
}

-- Performance
set_options {
  updatetime = 300, -- Faster diagnostics and CursorHold
}

-- Diagnostics
local sign_text = {
  [vim.diagnostic.severity.ERROR] = "\u{F057}",
  [vim.diagnostic.severity.WARN] = "\u{F071}",
  [vim.diagnostic.severity.INFO] = "\u{F05A}",
  [vim.diagnostic.severity.HINT] = "\u{F0335}",
}

local sign_hl = {
  [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
  [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
  [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
  [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
}

vim.diagnostic.config {
  virtual_text = true,
  severity_sort = true,
  signs = { text = sign_text },
  status = {
    -- Drop the default colon in "icon:1"; "icon 1" reads cleaner.
    format = function(counts)
      local parts = {}
      for severity = 1, #vim.diagnostic.severity do
        local count = counts[severity]
        if count then
          parts[#parts + 1] = ("%%#%s#%s %d%%##"):format(sign_hl[severity], sign_text[severity], count)
        end
      end
      return table.concat(parts, " ")
    end,
  },
  float = { border = "rounded", source = true },
}

-- Bundled plugins to disable
for _, name in ipairs { "gzip", "zip", "zipPlugin", "tar", "tarPlugin", "matchit" } do
  vim.g["loaded_" .. name] = 1
end
