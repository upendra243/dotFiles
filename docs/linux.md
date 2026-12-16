# Linux setup notes

Supported package managers: **apt** (Debian/Ubuntu), **dnf** (Fedora), **pacman** (Arch).

## What gets installed

| Step | Debian/Ubuntu/Fedora | Arch |
|---|---|---|
| Base packages (asks first) | git, zsh, build tools, zsh plugins | Everything, including all CLI tools |
| Sway desktop (optional, default no) | sway, waybar, fuzzel, mako, swaylock/idle, grim/slurp, foot | same + Ghostty |
| Linuxbrew (asks first) | CLI tools from `packages/Brewfile` (current neovim, starship, eza...) | not needed |
| Nerd Font (asks first) | JetBrainsMono Nerd Font into `~/.local/share/fonts` | from pacman |

Distro repos often carry old versions of Neovim and similar tools, and LazyVim needs a recent Neovim. Linuxbrew
gives the same versions as macOS without touching system packages. It lives in `/home/linuxbrew`.

For servers and WSL, skip the Sway desktop. The shell, tmux and Neovim setup works on its own.

## Starting Sway

From a TTY, log in and run `sway`. From a display manager (GDM, SDDM), pick the **Sway** session.

The config uses `alt` as the modifier to match macOS. If you prefer the Super key, change `set $mod Mod1` to
`set $mod Mod4` at the top of `~/.config/sway/config`.

## Caps Lock = Esc on tap, Ctrl on hold

Sway maps Caps Lock to Escape out of the box. For tap/hold behaviour like Karabiner on macOS, use keyd.
It is a system daemon, so it's a manual opt-in:

```bash
sudo apt install keyd                       # or dnf / pacman
sudo cp linux/keyd/default.conf /etc/keyd/default.conf
sudo systemctl enable --now keyd
```

Then remove the `xkb_options caps:escape` line from the Sway config.

## Login shell

If your shell is bash, the installer offers to switch it to zsh (`chsh`, default **no**). Your `~/.bashrc` is never
changed. Your `~/.profile` is copied into `~/.zprofile.local` because zsh doesn't read it.
