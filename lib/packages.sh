# shellcheck shell=bash
# Package installation. This is the only step that may need admin rights:
#   macOS: installing Homebrew itself (its installer asks for your password once)
#   Linux: apt/dnf/pacman need sudo
# Use --no-packages to skip it entirely and only link configs.

install_packages_darwin() {
  if ! command -v brew >/dev/null 2>&1; then
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [ -x "$b" ] && eval "$("$b" shellenv)" && break
    done
  fi
  if ! command -v brew >/dev/null 2>&1; then
    ask_yn "Homebrew is not installed. Install it now (official installer, asks for your password)?" y ||
      { warn "Skipping packages: Homebrew is required on macOS."; return 0; }
    run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    [ "$DRY_RUN" = 1 ] && return 0
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [ -x "$b" ] && eval "$("$b" shellenv)" && break
    done
  fi
  run brew bundle --file="$DOTFILES_DIR/packages/Brewfile"
}

install_packages_linux() {
  local mgr list pkgs
  for mgr in apt-get dnf pacman; do command -v "$mgr" >/dev/null 2>&1 && break; mgr=''; done
  [ -n "$mgr" ] || { warn "No supported package manager (apt-get, dnf, pacman). Install packages yourself."; return 0; }
  list="$DOTFILES_DIR/packages/${mgr%-get}.txt"
  [ -f "$list" ] || { warn "No package list for $mgr ($list)."; return 0; }
  pkgs=$(grep -Ev '^[[:space:]]*(#|$)' "$list" | tr '\n' ' ')
  info "Packages: $pkgs"
  ask_yn "Install them with sudo $mgr?" y || { info "Skipped."; return 0; }
  case "$mgr" in
    apt-get) run sudo apt-get update && run sudo apt-get install -y $pkgs ;;
    dnf) run sudo dnf install -y $pkgs ;;
    pacman) run sudo pacman -S --needed --noconfirm $pkgs ;;
  esac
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
