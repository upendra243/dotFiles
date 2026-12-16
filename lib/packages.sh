# shellcheck shell=bash
# Package installation. This is the only part that may need admin rights:
#   macOS: Homebrew's installer creates /opt/homebrew once
#   Linux: apt/dnf/pacman need sudo; Linuxbrew's installer creates /home/linuxbrew once
# Use --no-packages to skip all of it and only link configs.

brew_shellenv() {
  local b
  command -v brew >/dev/null 2>&1 && return 0
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
    if [ -x "$b" ]; then eval "$("$b" shellenv)"; return 0; fi
  done
  return 1
}

install_homebrew() {
  brew_shellenv && return 0
  ask_yn "$1" y || return 1
  run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  [ "$DRY_RUN" = 1 ] && return 0
  brew_shellenv
}

brew_bundle() {
  run brew bundle --file="$DOTFILES_DIR/packages/Brewfile" ||
    warn "Some Homebrew packages failed. Re-run: brew bundle --file=$DOTFILES_DIR/packages/Brewfile"
}

install_packages_darwin() {
  install_homebrew "Homebrew is not installed. Install it now (official installer, asks for your password)?" ||
    { warn "Skipping packages: Homebrew is required on macOS."; return 0; }
  local karabiner=0
  if ! brew list --cask karabiner-elements >/dev/null 2>&1 &&
    ask_yn "Install Karabiner-Elements (Caps Lock = Esc on tap, Ctrl on hold)? It needs a keyboard driver you approve in System Settings." n; then
    karabiner=1
  fi
  brew_bundle
  if [ "$karabiner" = 1 ]; then
    if run brew install --cask karabiner-elements; then
      info "Open Karabiner-Elements once and approve its driver and Input Monitoring in System Settings."
    else
      warn "Karabiner-Elements failed. Re-run: brew install --cask karabiner-elements"
    fi
  fi
}

linux_pkg_manager() {
  local mgr
  for mgr in apt-get dnf pacman; do
    command -v "$mgr" >/dev/null 2>&1 && { printf '%s' "$mgr"; return 0; }
  done
  return 1
}

# install_list MANAGER FILE
install_list() {
  local mgr=$1 list=$2 pkgs
  [ -f "$list" ] || { warn "No package list $list"; return 0; }
  pkgs=$(grep -Ev '^[[:space:]]*(#|$)' "$list" | tr '\n' ' ')
  info "Packages: $pkgs"
  # shellcheck disable=SC2086  # word splitting of the package list is intended
  case "$mgr" in
    apt-get) run sudo apt-get update && run sudo apt-get install -y $pkgs ;;
    dnf) run sudo dnf install -y $pkgs ;;
    pacman) run sudo pacman -S --needed --noconfirm $pkgs ;;
  esac
}

install_nerd_font_linux() {
  local dir="$HOME/.local/share/fonts/JetBrainsMonoNerd" tmp
  if command -v fc-list >/dev/null 2>&1 && fc-list | grep -qi 'JetBrainsMono Nerd'; then return 0; fi
  ask_yn "Download JetBrainsMono Nerd Font into ~/.local/share/fonts (from the nerd-fonts GitHub releases)?" y || return 0
  tmp=$(mktemp -d)
  run curl -fsSL -o "$tmp/font.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz &&
    run mkdir -p "$dir" &&
    run tar -xJf "$tmp/font.tar.xz" -C "$dir" &&
    run fc-cache -f "$dir" &&
    ok "font installed"
  rm -rf "$tmp"
}

install_packages_linux() {
  local mgr name
  mgr=$(linux_pkg_manager) || { warn "No supported package manager (apt-get, dnf, pacman). Install packages yourself."; return 0; }
  name=${mgr%-get}

  if ask_yn "Install base packages with sudo $mgr?" y; then
    install_list "$mgr" "$DOTFILES_DIR/packages/$name.txt"
  fi
  if ask_yn "Install the Sway tiling desktop (sway, waybar, fuzzel, mako, ...)? Skip on servers/WSL." n; then
    install_list "$mgr" "$DOTFILES_DIR/packages/$name-desktop.txt"
  fi

  # Arch packages are current. Elsewhere, Linuxbrew gives the same tool versions as macOS.
  if [ "$mgr" != pacman ]; then
    if install_homebrew "Install Homebrew for Linux for up-to-date CLI tools (neovim, starship, eza, ...)?"; then
      brew_bundle
    else
      info "Skipped Linuxbrew. Tools missing from your distro just won't be used."
    fi
    install_nerd_font_linux
  fi
}

install_packages() {
  case "$OS" in
    darwin) install_packages_darwin ;;
    linux) install_packages_linux ;;
  esac
}

# Offer to make zsh the login shell. Only changes YOUR account's shell.
ensure_zsh_login_shell() {
  local zsh_path
  [ "${SHELL##*/}" = zsh ] && return 0
  zsh_path=$(command -v zsh) || { warn "zsh is not installed; keeping $SHELL."; return 0; }
  ask_yn "Your login shell is $SHELL. Switch it to zsh (chsh asks for your password)?" n ||
    { info "Kept $SHELL. Run 'chsh -s $zsh_path' any time."; return 0; }
  grep -qx "$zsh_path" /etc/shells || { warn "$zsh_path is not in /etc/shells; add it (needs sudo), then run chsh."; return 0; }
  run chsh -s "$zsh_path"
}
