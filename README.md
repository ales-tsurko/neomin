# Neomin

A small, native-first Neovim configuration. Neovim is meant to be the text
editor in a terminal-based workflow, not a full IDE. File navigation, terminals,
agents, and code review are handled by surrounding tools.

Requires Neovim 0.12+ and uses the built-in `vim.pack` package manager.




## Usage

It can live besides your normal config.

```sh
NVIM_APPNAME=neomin nvim
```

This repository is `~/.config/neomin`, plugin state lives in the usual Neovim
data directories for that app name.




## Structure

| Path | What it holds |
| --- | --- |
| `init.lua` | Load order. |
| `lua/settings.lua` | Editor options: indentation, search, completion behavior, diagnostics, UI. |
| `lua/keybindings.lua` | Every user key mapping. Leader is `<Space>`. |
| `lua/filetype.lua` | Per-filetype options: widths, wrapping, indentation. |
| `lua/plugins.lua` | Plugins and setup. |
| `lua/theme.lua` | Colorscheme. |
| `lua/lib/` | Support code for the statusline, completion popup, LSP switch, and terminal toggle. It is plumbing: change it only when that feature needs changing. |

The statusline has a clickable LSP indicator at the far right, it toggles all
language servers (`:LspToggle` does the same).

`<A-Tab>` opens the oil file browser in a split, image files render in its
preview, and images referenced from markdown render inline. Requires a
kitty-graphics terminal (kitty or Ghostty) or tmux with passthrough enabled.

`<C-Esc>` toggles a shell in a bottom split. The shell keeps running while the
split is hidden.




## Plugins

Add a plugin with `vim.pack.add` and configure it in `lua/plugins.lua`, put its
mappings in `lua/keybindings.lua`. Update plugins with `:lua vim.pack.update()`,
then restart. Missing treesitter parsers and Mason servers install themselves on
startup.
