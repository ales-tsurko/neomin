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
}, { load = true })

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
}, { load = true })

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

-- dropbar - IDE-like breadcrumbs {{{
vim.pack.add({
  { src = "https://github.com/Bekaboo/dropbar.nvim" },
})

require("dropbar").setup()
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

-- nvim-lspconfig - language server configurations {{{
vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig" },
})
-- }}}

-- mason - installs the language servers {{{
vim.pack.add({
  { src = "https://github.com/mason-org/mason.nvim" },
  { src = "https://github.com/mason-org/mason-lspconfig.nvim" },
})

require("mason").setup()

-- Servers used by the original config, minus efm (it had no formatters configured).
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

-- LSP completion {{{
-- Opt-in in 0.12; trigger it from the server's trigger characters.
-- Kind text in the menu reads as a word; icons are faster to scan than "Function"/"Variable".
-- The icon inherits the theme-derived PmenuKind/PmenuKindSel colors from completion.lua.
local completion_kind_icons = {
  Text = "\u{F027F}",
  Method = "\u{F01A7}",
  Function = "\u{F0295}",
  Constructor = "\u{F423}",
  Field = "\u{F0722}",
  Variable = "\u{F002B}",
  Class = "\u{F0831}",
  Interface = "\u{F0E8}",
  Module = "\u{F487}",
  Property = "\u{F0722}",
  Unit = "\u{F046D}",
  Value = "\u{F03A0}",
  Enum = "\u{F15D}",
  Keyword = "\u{F030B}",
  Snippet = "\u{F44F}",
  Color = "\u{F03D8}",
  File = "\u{F0219}",
  Reference = "\u{F0207}",
  Folder = "\u{F024B}",
  EnumMember = "\u{F15D}",
  Constant = "\u{F03FF}",
  Struct = "\u{F0645}",
  Event = "\u{F0E7}",
  Operator = "\u{F0195}",
  TypeParameter = "\u{F0284}",
}

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    vim.lsp.completion.enable(true, ev.data.client_id, ev.buf, {
      autotrigger = true,
      convert = function(item)
        local kind = vim.lsp.protocol.CompletionItemKind[item.kind]
        local icon = kind and completion_kind_icons[kind]
        return icon and { kind = icon } or {}
      end,
    })
  end,
})
-- }}}

-- Diagnostics {{{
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
}, { load = true })

require("render-markdown").setup {
  -- Native LSP completion is enabled for every attached server.
  completions = { lsp = { enabled = true } },
}
-- }}}

-- follow-md-links - open links under the cursor with <CR> {{{
vim.pack.add({
  { src = "https://github.com/jghauser/follow-md-links.nvim" },
}, { load = true })
-- }}}

-- orgmode - org files, agenda and capture {{{
vim.pack.add({
  { src = "https://github.com/nvim-orgmode/orgmode" },
  { src = "https://github.com/nvim-orgmode/org-bullets.nvim" },
})

require("orgmode").setup {
  org_agenda_files = "~/org/**/*",
  org_default_notes_file = "~/org/index.org",
  org_todo_keywords = { "TODO", "IN-REVIEW", "|", "DONE" },
  mappings = {
    org = require("keybindings").orgmode,
  },
}

-- Bullets replace the leading stars, so orgmode's own star hiding stays off.
require("org-bullets").setup()
-- }}}

-- vim:tabstop=2 shiftwidth=2 syntax=lua foldmethod=marker foldlevelstart=0
