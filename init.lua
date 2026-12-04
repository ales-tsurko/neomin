-- Neomin: a small, native-first Neovim configuration. See README.md.
-- Settings and colors load first. The statusline loads last because it installs
-- its own <MouseMove> hover hook.
require "settings"
require "theme"
require "keybindings"
require "filetype"
require "lib.completion"
require "lib.lsp-switch"
require "lib.terminal"
require "plugins"
require "lib.session"
require "lib.statusline"
