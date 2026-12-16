# dotFiles

A keyboard-driven, distraction-free tiling workspace for **macOS and Linux**, installed with one command.
Vim keys everywhere: window manager, terminal multiplexer and editor use the same `h j k l`.

> **Status:** work in progress, built in phases.
>
> | Phase | What | Status |
> |---|---|---|
> | 0 | Installer: backup, migration, symlinks, restore, guardrails | ✅ |
> | 1 | Shell & terminal: zsh, starship, Ghostty, modern CLI tools | ⏳ |
> | 2 | Editor & multiplexer: Neovim (LazyVim), tmux | ⏳ |
> | 3 | macOS tiling: AeroSpace, Karabiner, macOS defaults | ⏳ |
> | 4 | Looks: SketchyBar, window borders, one theme everywhere | ⏳ |
> | 5 | Linux parity: Sway, Waybar | ⏳ |
> | 6 | CI: full install test on macOS and Ubuntu | ⏳ |
> | 7 | Docs & demo recordings | ⏳ |

<!-- Demo GIF goes here (Phase 7) -->

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/upendra243/dotFiles/master/install.sh)"
```

Or from a clone:

```bash
git clone https://github.com/upendra243/dotFiles.git ~/.dotfiles
~/.dotfiles/install.sh --dry-run   # see what would change
~/.dotfiles/install.sh
```

Using a fork? Set `DOTFILES_REPO=https://github.com/<you>/dotFiles.git` before the one-liner.

## Safe by design

- **User-level only.** Everything is a symlink in your `$HOME`. Nothing is written to `/etc` or other system paths.
  The only steps that may ask for your password are installing packages and (optionally) changing your login shell.
  `--no-packages` skips packages entirely.
- **Your files are backed up first.** Anything replaced goes to `~/.dotfiles-backup/<timestamp>/`.
  `./install.sh --restore` puts it all back.
- **Your personal settings stay on your machine.** The installer moves what's personal in your current
  `.zshrc`, `.zprofile` and `.gitconfig` into `*.local` files that git never tracks.
  It runs automatically or asks you block by block.
- **The repo stays generic.** A pre-commit hook and CI block emails, home paths, IP addresses and secrets.

| In this repo (public, generic) | Only on your machine (never committed) |
|---|---|
| `~/.zshrc`, `~/.zprofile`, `~/.config/zsh/` | `~/.zshrc.local`, `~/.zprofile.local` |
| `~/.gitconfig` | `~/.gitconfig.local` (name, email, credentials) |

## Docs

- [Install, migration and restore](docs/install.md)

## Legacy

The original 2015 Ubuntu + i3 setup is kept at tag [`v0-legacy`](../../tree/v0-legacy).
