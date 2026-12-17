# Keybindings

One idea everywhere: **`h j k l` move, `shift` + `h j k l` moves things.**
The window manager uses `alt`, tmux uses `Ctrl-a`, and Neovim uses `space`.

## Window manager: AeroSpace (macOS) and Sway (Linux)

| Keys | Action |
|---|---|
| `alt enter` | New terminal |
| `alt d` | Launcher (Linux: fuzzel. macOS: set Raycast's hotkey to `alt d`) |
| `alt h/j/k/l` | Focus left / down / up / right |
| `alt shift h/j/k/l` | Move window |
| `alt 1-9` | Go to workspace |
| `alt shift 1-9` | Send window to workspace |
| `alt tab` | Previous workspace |
| `alt n` / `alt p` | Next / previous workspace |
| `alt shift tab` | Move workspace to the next monitor |
| `alt f` | Fullscreen |
| `alt shift space` | Toggle floating |
| `alt e` | Tiles: toggle split direction |
| `alt s` / `alt w` | Stacked / tabbed (AeroSpace: accordion) |
| `alt r`, then `h/j/k/l`, `esc` | Resize mode |
| `alt minus` / `alt equal` | Shrink / grow (macOS) |
| `alt shift q` | Close window |
| `alt shift c` | Reload config |

macOS only, **service mode** (`alt shift ;`, then one key):
`r` reset the layout · `f` float/tile · `backspace` close the other windows ·
`alt shift h/j/k/l` join with the neighbour (like i3's split) · `esc` reload and exit.

Linux only: `alt b` / `alt v` split horizontally / vertically · `alt minus` show scratchpad ·
`alt shift minus` move to scratchpad · `alt space` toggle focus between floating and tiled ·
`alt a` focus parent · `alt q` lock screen · `Print` copies a screenshot of a region.

Workspace homes (macOS rules in `aerospace.toml`, easy to edit): 1 terminal · 2 browser · 3 editor/IDE · 4 Teams · 5 Outlook · 6 Claude · 7 ChatGPT · 8 free · 9 everything else. Small utilities (Wispr Flow, Raycast, System Settings, ...) float on the current workspace.

## tmux (prefix `Ctrl-a`)

| Keys | Action |
|---|---|
| `Ctrl h/j/k/l` | Move between panes **and** Neovim splits (no prefix) |
| `prefix \|` / `prefix -` | Split right / below (keeps the directory) |
| `prefix c` | New window |
| `prefix 1-9` | Go to window |
| `prefix h/j/k/l` | Select pane |
| `prefix H/J/K/L` | Resize (hold to repeat) |
| `prefix z` | Zoom pane |
| `prefix f` | Pick a project and jump to its session (`tms`) |
| `prefix s` | Session tree |
| `prefix [` | Copy mode: `v` select, `Ctrl-v` block, `y` yank |
| `prefix Ctrl-l` | Clear the screen |
| `prefix r` | Reload config |
| `prefix d` | Detach |

## Neovim (LazyVim, leader `space`)

Press `space` and wait: which-key lists everything. The most useful ones:

| Keys | Action |
|---|---|
| `jj` | Escape (insert mode) |
| `space space` | Find files |
| `space /` | Grep the project |
| `space ,` | Switch buffer |
| `space bl` / `space bs` | List buffers / switch by name (from the old .vimrc) |
| `space e` | File explorer |
| `space gg` | lazygit |
| `gd` / `gr` / `K` | Definition / references / hover docs |
| `space ca` | Code action |
| `space cf` | Format |
| `space \|` / `space -` | Split right / below |
| `Ctrl h/j/k/l` | Move between splits and tmux panes |
| `space l` | Plugin manager (Lazy) |

## Shell (zsh, vi mode)

| Keys | Action |
|---|---|
| `Esc` or `jj` | Normal mode (block cursor) |
| `v` (normal mode) | Edit the command in Neovim |
| `Ctrl-r` | Fuzzy search history |
| `Ctrl-t` | Fuzzy pick a file |
| `Alt-c` | Fuzzy cd |
| `→` or `Ctrl-space` | Accept the suggestion |
| `Ctrl-p` / `Ctrl-n` | History search by prefix |
| `Ctrl-a` / `Ctrl-e` | Start / end of line |

Commands: `z <part-of-dir>` jump · `zi` pick a directory · `y` file manager (yazi) · `lg` lazygit ·
`tms` tmux session for a project · `ll` / `lt` list / tree · `dots` cd to this repo · `reload` restart zsh.

## Caps Lock

Tap = `Esc`, hold = `Ctrl`, which makes `Ctrl h/j/k/l` comfortable.
macOS: Karabiner-Elements (opt-in during install). Linux: Sway maps Caps Lock to Esc. For tap/hold use keyd
([linux.md](linux.md)).
