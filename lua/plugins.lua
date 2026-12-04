-- devicons {{{
vim.pack.add({
  { src = "https://github.com/nvim-tree/nvim-web-devicons" },
})
-- }}}

-- nvim-treesitter - parsers and highlighting {{{
-- Parser revisions are pinned by the plugin, so update them together with it.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      require("nvim-treesitter").update():wait()
    end
  end,
})

vim.pack.add({
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

local treesitter = require("nvim-treesitter")
treesitter.setup()
treesitter.install {
  "c",
  "comment",
  "cpp",
  "css",
  "diff",
  "dockerfile",
  "elixir",
  "git_rebase",
  "gitcommit",
  "gitignore",
  "go",
  "html",
  "javascript",
  "json",
  "julia",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "regex",
  "rust",
  "scheme",
  "supercollider",
  "toml",
  "typescript",
  "vimdoc",
  "wgsl",
  "yaml",
  -- "nu",
  -- "org",
}

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].syntax = "off"
    end
  end,
})
-- }}}

-- image.nvim - kitty graphics images in markdown and image files {{{
vim.pack.add({
  { src = "https://github.com/3rd/image.nvim" },
})

require("image").setup {
  integrations = {
    markdown = { enabled = true },
    asciidoc = { enabled = false },
    neorg = { enabled = false },
    syslang = { enabled = false },
    typst = { enabled = false },
  },
}
-- }}}

-- gitsigns - git hunk signs and actions {{{
vim.pack.add({
  { src = "https://github.com/lewis6991/gitsigns.nvim" },
})

require("gitsigns").setup {
  current_line_blame = true,
  current_line_blame_opts = {
    virt_text_pos = "right_align",
  },
  preview_config = {
    border = "rounded",
  },
}
-- }}}

-- diffview+ - git diff, history, and merge resolution {{{
vim.pack.add({
  { src = "https://github.com/dlyongemallo/diffview-plus.nvim" },
})

require("diffview").setup {
  view = {
    default = { layout = "diff1_inline" },
    file_history = { layout = "diff1_inline" },
    cycle_layouts = { default = { "diff1_inline", "diff2_vertical" } },
  },
}
-- }}}

-- nvim-bqf - better quickfix window {{{
vim.pack.add({
  { src = "https://github.com/kevinhwang91/nvim-bqf" },
})

require("bqf").setup {
  auto_resize_height = true,
}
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

-- oil - file browser in a split {{{
vim.pack.add({
  { src = "https://github.com/stevearc/oil.nvim" },
})

local oil = require("oil")
local oil_editor_win
local oil_opening = false

-- Windows owned by the browser: oil directories and oil's preview.
local function oil_windows()
  local wins = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "oil" or vim.w[win].oil_preview then
      wins[#wins + 1] = win
    end
  end
  return wins
end

local function oil_close()
  for _, win in ipairs(oil_windows()) do
    if vim.api.nvim_win_is_valid(win) then
      pcall(vim.api.nvim_win_close, win, true)
    end
  end
  if oil_editor_win and vim.api.nvim_win_is_valid(oil_editor_win) then
    vim.api.nvim_set_current_win(oil_editor_win)
  end
end

-- Closing while oil is still loading makes it restore focus to a window that is
-- already gone, so ignore toggles until the browser finishes opening.
local function oil_request_close()
  if not oil_opening then
    oil_close()
  end
end

local function oil_select()
  if oil_opening then
    return
  end
  local editor_win = oil_editor_win
  oil.select({}, function(err)
    if err then
      return
    end
    local buf = vim.api.nvim_get_current_buf()
    local browser_win = vim.api.nvim_get_current_win()
    -- Directories stay in the browser; only files return to the editor.
    if vim.bo[buf].filetype == "oil" then
      return
    end
    if not (editor_win and vim.api.nvim_win_is_valid(editor_win)) then
      return
    end
    vim.api.nvim_win_set_buf(editor_win, buf)
    oil_close()
    if browser_win ~= editor_win and vim.api.nvim_win_is_valid(browser_win) then
      pcall(vim.api.nvim_win_close, browser_win, true)
    end
    vim.api.nvim_set_current_win(editor_win)
  end)
end

local function oil_toggle()
  if oil_opening then
    return
  end
  if #oil_windows() > 0 then
    oil_request_close()
    return
  end
  oil_editor_win = vim.api.nvim_get_current_win()
  oil_opening = true
  vim.cmd("topleft 20split")
  oil.open(nil, nil, function()
    if not oil.get_cursor_entry() then
      oil_opening = false
      return
    end
    oil.open_preview(nil, function()
      oil_opening = false
    end)
  end)
end

vim.api.nvim_create_user_command("OilToggle", oil_toggle, { desc = "Toggle the oil file browser" })

oil.setup {
  default_file_explorer = true,
  columns = { "icon", "permissions", "mtime", "size" },
  delete_to_trash = true,
  skip_confirm_for_simple_edits = true,
  -- image.nvim only draws real image buffers, so load them for the preview.
  preview_win = { preview_method = "load" },
  keymaps = {
    ["<CR>"] = oil_select,
    ["<C-p>"] = "actions.preview",
    ["q"] = oil_request_close,
    ["<C-c>"] = oil_request_close,
    ["-"] = "actions.parent",
    ["_"] = "actions.open_cwd",
    ["`"] = "actions.cd",
    ["~"] = { "actions.cd", opts = { scope = "tab" } },
    ["gs"] = "actions.change_sort",
    ["gx"] = "actions.open_external",
    ["g."] = "actions.toggle_hidden",
    ["g\\"] = "actions.toggle_trash",
  },
  view_options = { show_hidden = true },
}
-- }}}

-- dropbar - IDE-like breadcrumbs {{{
vim.pack.add({
  { src = "https://github.com/Bekaboo/dropbar.nvim" },
})

require("dropbar").setup()
-- }}}

-- murmur - highlight the cursor word and flash yanked text {{{
vim.pack.add({
  { src = "https://github.com/nyngwang/murmur.lua" },
})

require("murmur").setup { max_len = 80 }
-- }}}

-- nvim-autopairs - insert closing brackets and quotes {{{
vim.pack.add({
  { src = "https://github.com/windwp/nvim-autopairs" },
})

require("nvim-autopairs").setup {}
-- }}}

-- nvim-surround - add, change, and delete surrounding pairs {{{
vim.pack.add({
  { src = "https://github.com/kylechui/nvim-surround", version = vim.version.range("4.x") },
})
-- }}}

-- sort - line and delimiter sorting {{{
vim.pack.add({
  { src = "https://github.com/sQVe/sort.nvim" },
})

-- Mappings live under <leader>s in keybindings.lua.
require("sort").setup { mappings = false }
-- }}}

-- LSP - language servers installed by Mason {{{
vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/mason-org/mason.nvim" },
  { src = "https://github.com/mason-org/mason-lspconfig.nvim" },
})

require("mason").setup()

require("mason-lspconfig").setup {
  ensure_installed = {
    "elixirls",
    "lua_ls",
    "pyright",
    "rust_analyzer",
    "slint_lsp",
    "taplo",
    "ts_ls",
    "wgsl_analyzer",
  },
}
-- }}}

-- which-key - keymap hints {{{
vim.pack.add({
  { src = "https://github.com/folke/which-key.nvim" },
})

require("which-key").setup { preset = "modern", delay = 0 }
-- }}}

-- render-markdown - rich markdown rendering {{{
vim.pack.add({
  { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
})

require("render-markdown").setup {
  -- Native LSP completion is enabled for every attached server.
  completions = { lsp = { enabled = true } },
}
-- }}}

-- follow-md-links - open links under the cursor with <CR> {{{
vim.pack.add({
  { src = "https://github.com/jghauser/follow-md-links.nvim" },
})
-- }}}

-- orgmode - org files, agenda and capture {{{
vim.pack.add({
  { src = "https://github.com/nvim-orgmode/orgmode" },
  { src = "https://github.com/nvim-orgmode/org-bullets.nvim" },
})

-- orgmode applies these itself during setup, so they cannot use vim.keymap.set.
require("orgmode").setup {
  org_agenda_files = "~/org/**/*",
  org_default_notes_file = "~/org/index.org",
  org_todo_keywords = { "TODO", "IN-REVIEW", "|", "DONE" },
  mappings = {
    org = {
      org_priority_up = "<S-UP>",
      org_priority_down = "<S-DOWN>",
      -- These orgmode defaults use the same keys; disable them so priority wins.
      org_timestamp_up_day = false,
      org_timestamp_down_day = false,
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
  },
}

-- Bullets replace the leading stars, so orgmode's own star hiding stays off.
require("org-bullets").setup()
-- }}}

-- vim:tabstop=2 shiftwidth=2 syntax=lua foldmethod=marker foldlevelstart=0
