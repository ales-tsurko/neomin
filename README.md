# Neomin

A Neovim configuration, that is meant to be the text editor in a terminal-based
workflow, not a full IDE.

Requires Neovim 0.12+ and uses the built-in `vim.pack` package manager.




## Usage

It can live besides your normal config.

```sh
NVIM_APPNAME=neomin nvim
```

This repository is `~/.config/neomin`, plugin state lives in the usual Neovim
data directories for that app name.

Sessions are per directory. A bare `nmin` restores the last session for the
current directory, saves it after layout changes, and saves it again on exit.
`:SessionSave` writes the current layout now, and `:SessionLoad` saves the active
session before switching to the one for the current directory. Starting with a
file argument stays transient: it neither restores nor saves a session.




## Structure

| Path | What it holds |
| --- | --- |
| `init.lua` | Load order. |
| `lua/settings.lua` | Editor options: indentation, search, diagnostics, UI. |
| `lua/keybindings.lua` | Every user key mapping. Leader is `<Space>`. |
| `lua/filetype.lua` | Per-filetype options: widths, wrapping, indentation. |
| `lua/plugins.lua` | Plugins and setup. |
| `lua/theme.lua` | Colorscheme. |
| `lua/lib/` | Support code for sessions, the statusline, LSP switch, and terminal toggle. It is plumbing: change it only when that feature needs changing. |

The statusline has a clickable LSP indicator at the far right, it toggles all
language servers (`:LspToggle` does the same).

`<A-Tab>` opens the oil file browser in a split, image files render in its
preview, and images referenced from markdown render inline. Requires a
kitty-graphics terminal (kitty or Ghostty) or tmux with passthrough enabled.

`<C-Esc>` toggles a shell in a bottom split. The shell keeps running while the
split is hidden.

## Plugins

Add a plugin with `vim.pack.add` and configure it in `lua/plugins.lua`, put its
mappings in `lua/keybindings.lua`. Update plugins with `:packupdate`, confirm
with `:write`, then restart. Remove a plugin by deleting its `vim.pack.add`
spec, restarting, and running `:packdel <name>`. Missing treesitter parsers and
Mason servers install themselves on startup.
