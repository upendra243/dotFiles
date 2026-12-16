# dotFiles

A keyboard-driven, distraction-free tiling workspace for **macOS and Linux**, installed with one command.
The window manager, terminal multiplexer, editor and shell all use the same Vim keys: `h j k l`.

<!-- Demo: run scripts/make-demos.sh and scripts/record-desktop.sh, then uncomment.
![Desktop](docs/assets/desktop.gif)
-->

| | macOS | Linux |
|---|---|---|
| Tiling window manager | [AeroSpace](https://github.com/nikitabobko/AeroSpace) | [Sway](https://swaywm.org) |
| Status bar | [SketchyBar](https://github.com/FelixKratz/SketchyBar) + [JankyBorders](https://github.com/FelixKratz/JankyBorders) | [Waybar](https://github.com/Alexays/Waybar) |
| Launcher | [Raycast](https://raycast.com) | [fuzzel](https://codeberg.org/dnkl/fuzzel) |
| Caps Lock → Esc / Ctrl | [Karabiner-Elements](https://karabiner-elements.pqrs.org) (opt-in) | xkb `caps:escape`, or [keyd](https://github.com/rvaiya/keyd) |
| Terminal | [Ghostty](https://ghostty.org) | Ghostty (foot fallback) |
| Shell | zsh + [starship](https://starship.rs), vi mode, fzf, zoxide, eza, bat, delta | same |
| Editor | Neovim + [LazyVim](https://lazyvim.org) | same |
| Multiplexer | tmux (`Ctrl-a`), seamless `Ctrl-hjkl` with Neovim | same |
| Theme | Tokyo Night + JetBrainsMono Nerd Font everywhere | same |

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/upendra243/dotFiles/master/install.sh)"
```

Or from a clone, trying a dry run first:

```bash
git clone https://github.com/upendra243/dotFiles.git ~/.dotfiles
~/.dotfiles/install.sh --dry-run
~/.dotfiles/install.sh
```

### Options with the one-liner

`bash -c` treats the first argument after the script as the script's name, so put a `-` placeholder before any
options:

```bash
# Review your old shell config block by block while migrating
bash -c "$(curl -fsSL https://raw.githubusercontent.com/upendra243/dotFiles/master/install.sh)" - --migrate interactive

# Configs only, no packages (never asks for your password)
bash -c "$(curl -fsSL https://raw.githubusercontent.com/upendra243/dotFiles/master/install.sh)" - --no-packages
```

All options are listed in [docs/install.md](docs/install.md#options). From a clone, just pass them directly:
`./install.sh --migrate interactive`.

- **Already have a clone?** The one-liner installs from `~/.dotfiles`. To make an existing clone the live copy, set
  `DOTFILES_DIR=/path/to/your/clone` before the one-liner. It runs `git pull` there and installs from it.
- **Using a fork?** Set `DOTFILES_REPO=https://github.com/<you>/dotFiles.git` before the one-liner.

After installing on macOS: allow AeroSpace in **System Settings → Privacy & Security → Accessibility**,
set Raycast's hotkey to `alt-d` if you like i3's launcher key, then log out and back in once.
See [docs/macos.md](docs/macos.md).

## Safe by design

- **User-level only.** Configs are symlinks in your `$HOME`; nothing is written to `/etc` or other system paths.
  Only package installs and an optional login-shell change ask for your password.
- **Backed up first.** Everything replaced goes to `~/.dotfiles-backup/<timestamp>/`, including your previous macOS
  settings. `./install.sh --restore` puts it all back.
- **Your personal settings stay yours.** What's personal in your current `.zshrc`, `.zprofile` and `.gitconfig`
  (PATHs, SSH aliases, tokens, git identity) moves into `*.local` files that git never tracks. This happens
  automatically, or block by block if you choose interactive mode.
- **The repo stays generic.** A pre-commit hook and CI block emails, home paths, IP addresses and secrets.

| In this repo (public, generic) | Only on your machine (never committed) |
|---|---|
| `~/.zshrc`, `~/.zprofile`, `~/.config/zsh/` | `~/.zshrc.local`, `~/.zprofile.local` |
| `~/.gitconfig` | `~/.gitconfig.local` (name, email, credentials) |

## Undo

There are two ways back, depending on how much you want to undo.

**Everything: `./install.sh --restore`.** It undoes the latest install run (`--restore all` undoes every run):

| Undone by `--restore` | Not undone (on purpose) |
|---|---|
| Every config link: shell, git, Neovim, tmux, Ghostty **and** the desktop | Installed Homebrew packages and apps ([how to remove them](docs/install.md#removing-packages)) |
| Your original `.zshrc`, `.zprofile`, `.gitconfig` come back exactly | Your `*.local` files (they hold your settings; delete them yourself) |
| macOS settings return to their previous values (Dock, menu bar, Spaces, key repeat, ...) | AeroSpace's login item (System Settings → General → Login Items) |
| SketchyBar and borders are stopped and no longer start at login | |

**Only the tiling desktop (macOS), keeping the terminal setup.** You do this by hand in System Settings and menus,
in three levels:

| Level | What you do | Result | Back to tiling |
|---|---|---|---|
| 1. Take a break | Disable/quit AeroSpace, `brew services stop sketchybar borders`, show the Dock and menu bar again | Normal macOS windows today | Reverse the same steps |
| 2. Keep it off | Level 1, plus remove AeroSpace from Login Items and restore your Mission Control, keyboard and Caps Lock settings | Stays off after restarts | Reverse the same steps |
| 3. Remove it | Level 2, plus uninstall AeroSpace, SketchyBar, borders (and Karabiner) | Desktop apps gone | Run the installer again |

Step-by-step instructions: [docs/macos.md → Turning the tiling desktop off](docs/macos.md#turning-the-tiling-desktop-off).

## Keys at a glance

| | Window manager (`alt`) | tmux (`Ctrl-a`) | Neovim (`space`) |
|---|---|---|---|
| Focus | `alt h/j/k/l` | `Ctrl h/j/k/l` (shared with Neovim) | `Ctrl h/j/k/l` |
| Move | `alt shift h/j/k/l` | — | — |
| Workspaces / windows | `alt 1-9`, `alt shift 1-9` | `prefix 1-9` | `space ,` buffers |
| Split | `alt e` toggle | `prefix \|` / `prefix -` | `space \|` / `space -` |
| Fullscreen / zoom | `alt f` | `prefix z` | — |
| Resize | `alt r` then `hjkl` | `prefix H/J/K/L` | — |
| Terminal / launcher | `alt enter` / Raycast | `prefix f` project picker | `space space` files |

Shell: vi mode (`jj` = Esc), `Ctrl-r` history, `Ctrl-t` files, `z <dir>` jump, `y` file manager.
Everything else: [docs/keybindings.md](docs/keybindings.md).

## Docs

- [Install, migration and restore](docs/install.md)
- [Keybindings](docs/keybindings.md)
- [macOS setup notes](docs/macos.md)
- [Linux setup notes](docs/linux.md)
- [Customizing and forking](docs/customizing.md)
- [Troubleshooting](docs/troubleshooting.md)

## Repo layout

```
install.sh            entry point (bash 3.2 compatible, so it runs on a fresh Mac)
lib/                  installer modules: backup, migrate, link, packages, macos
home/                 mirrored into $HOME as symlinks (home/.config/<app> -> ~/.config/<app>)
packages/             Brewfile and apt/dnf/pacman lists
macos/defaults.sh     macOS settings, with automatic restore script
linux/keyd/           optional Caps Lock daemon config (system-level, manual)
bin/                  small tools on PATH (tms: tmux sessionizer)
scripts/              guardrails and demo recording
docs/                 documentation and demo tapes
```

## Legacy

The original 2015 Ubuntu + i3 setup is kept at tag [`v0-legacy`](../../tree/v0-legacy).
