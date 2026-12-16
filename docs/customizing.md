# Customizing and forking

## Machine-specific settings: `.local` files

Settings that belong to one machine or one person go in files that are never committed:

| File | Loaded by | Use it for |
|---|---|---|
| `~/.zshrc.local` | end of `~/.zshrc` | aliases, functions, tool init (nvm, pyenv), work PATHs |
| `~/.zprofile.local` | end of `~/.zprofile` | login environment variables |
| `~/.gitconfig.local` | end of `~/.gitconfig` | name, email, credential helpers, `url.insteadOf` |

They load last, so they override anything in the repo.

Secrets (tokens, keys) are better kept outside shell files entirely: the macOS Keychain
(`security find-generic-password -w -s NAME`), 1Password CLI, or the tool's own credential file
(`~/.aws/credentials`).

## Editing configs

Configs are symlinks into the repo, so you edit them in place and commit:

```bash
nvim ~/.config/aerospace/aerospace.toml   # the same file as home/.config/aerospace/aerospace.toml
dots && git diff
```

Add a new app: put its folder in `home/.config/<app>/` and run `./install.sh` again. Already-linked files are
skipped. If an app only makes sense on one OS, add it to `DARWIN_ONLY` or `LINUX_ONLY` in `lib/link.sh`.

## Forking

1. Fork on GitHub.
2. Install with your fork:
   `DOTFILES_REPO=https://github.com/<you>/dotFiles.git bash -c "$(curl -fsSL https://raw.githubusercontent.com/<you>/dotFiles/master/install.sh)"`
3. Change the `DOTFILES_REPO` default in `install.sh` and the URLs in `README.md`.

The guardrails keep your fork shareable. `./install.sh` points git at `.githooks/`, whose pre-commit hook runs
`scripts/check-personal.sh` (emails, home paths, IPs, keys) and gitleaks. If a line is a deliberate false positive,
add `personal-check: allow` to it.

## Changing the theme

Tokyo Night colors are set in these files:

| App | File |
|---|---|
| Ghostty | `home/.config/ghostty/config` (`palette`, `background`, ...) |
| Neovim | `home/.config/nvim/lua/plugins/colorscheme.lua` |
| tmux | bottom of `home/.config/tmux/tmux.conf` |
| SketchyBar | `home/.config/sketchybar/colors.sh` |
| Borders | `home/.config/borders/bordersrc` |
| Sway / Waybar / fuzzel / mako | `client.*` lines, `style.css`, `[colors]`, `config` |
| Prompt and fzf | `home/.config/starship.toml`, `FZF_DEFAULT_OPTS` in `home/.config/zsh/tools.zsh` |

## Packages

Add command-line tools to `packages/Brewfile` (it's used on macOS and Linuxbrew) and Arch packages to
`packages/pacman.txt`. macOS-only apps go inside the `if OS.mac?` block.
