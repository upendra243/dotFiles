#!/usr/bin/env bash
# dotfiles installer for macOS and Linux.
#
#   One-liner on a fresh machine:
#     bash -c "$(curl -fsSL https://raw.githubusercontent.com/upendra243/dotFiles/master/install.sh)"
#
#   From a clone:
#     ./install.sh [options]
#
# Everything is installed for the current user only (symlinks in $HOME).
# Run ./install.sh --help for options.
set -euo pipefail

DOTFILES_REPO=${DOTFILES_REPO:-https://github.com/upendra243/dotFiles.git}

usage() {
  cat <<'EOF'
Usage: install.sh [options]

  -n, --dry-run          Show what would happen; change nothing.
  -y, --yes              Non-interactive: take the safe defaults
                         (auto-migrate into *.local files, keep current login shell).
      --no-packages      Only link configs. Never needs sudo / admin rights.
      --migrate MODE     auto | interactive | skip   (default: ask)
      --restore [ID|all] Undo the latest install run (or a given one / all of them).
      --list-backups     Show install runs that can be restored.
  -h, --help             Show this help.

Environment:
  DOTFILES_DIR    Where the repo is cloned by the one-liner (default: ~/.dotfiles)
  DOTFILES_REPO   Repo to clone (default: this repo; point it at your fork)
EOF
}

# --- Bootstrap: when run via curl, clone the repo and re-run from the clone ----
SCRIPT_DIR=''
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
fi
if [ -z "$SCRIPT_DIR" ] || [ ! -f "$SCRIPT_DIR/lib/common.sh" ]; then
  target=${DOTFILES_DIR:-$HOME/.dotfiles}
  if [ "$(uname -s)" = Darwin ] && ! xcode-select -p >/dev/null 2>&1; then
    echo "Installing Xcode Command Line Tools (provides git). Re-run this command when it finishes."
    xcode-select --install || true
    exit 1
  fi
  command -v git >/dev/null 2>&1 || { echo "git is required. Install it with your package manager and re-run." >&2; exit 1; }
  if [ -d "$target/.git" ]; then
    echo "Updating $target"
    git -C "$target" pull --ff-only
  else
    echo "Cloning $DOTFILES_REPO into $target"
    git clone "$DOTFILES_REPO" "$target"
  fi
  exec bash "$target/install.sh" "$@"
fi

DOTFILES_DIR=$SCRIPT_DIR
export DOTFILES_DIR

# --- Options -------------------------------------------------------------------
DRY_RUN=0 ASSUME_YES=0 WITH_PACKAGES=1 MIGRATE_MODE='' ACTION=install RESTORE_ID=''
while [ $# -gt 0 ]; do
  case "$1" in
    -n | --dry-run) DRY_RUN=1 ;;
    -y | --yes) ASSUME_YES=1 ;;
    --no-packages) WITH_PACKAGES=0 ;;
    --migrate)
      MIGRATE_MODE=${2:-}
      case "$MIGRATE_MODE" in auto | interactive | skip) ;; *) echo "--migrate needs auto|interactive|skip" >&2; exit 2 ;; esac
      shift ;;
    --restore)
      ACTION=restore
      case "${2:-}" in '' | -*) ;; *) RESTORE_ID=$2; shift ;; esac ;;
    --list-backups) ACTION=list ;;
    -h | --help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

# shellcheck source=lib/common.sh
. "$DOTFILES_DIR/lib/common.sh"
# shellcheck source=lib/backup.sh
. "$DOTFILES_DIR/lib/backup.sh"
# shellcheck source=lib/link.sh
. "$DOTFILES_DIR/lib/link.sh"
# shellcheck source=lib/migrate.sh
. "$DOTFILES_DIR/lib/migrate.sh"
# shellcheck source=lib/packages.sh
. "$DOTFILES_DIR/lib/packages.sh"
# shellcheck source=lib/macos.sh
. "$DOTFILES_DIR/lib/macos.sh"

if [ "$DOTFILES_INPUT" != /dev/tty ]; then exec 9<"$DOTFILES_INPUT"; fi
[ "$(id -u)" -eq 0 ] && die "Don't run this as root. Everything installs for your own user."
detect_os

case "$ACTION" in
  list) step "Install runs in $(tilde "$BACKUP_ROOT")"; list_backups; exit 0 ;;
  restore) restore_backups "$RESTORE_ID"; ok "Restore finished. Open a new terminal."; exit 0 ;;
esac

step "dotfiles -> $(tilde "$HOME") ($OS)"
info "repo:    $(tilde "$DOTFILES_DIR")"
info "backups: $(tilde "$BACKUP_DIR")"
[ "$DRY_RUN" = 1 ] && info "${C_YELLOW}dry run: nothing will be changed${C_RESET}"

if [ "$WITH_PACKAGES" = 1 ]; then
  step "Packages"
  install_packages
fi

step "Migrate personal settings into *.local files"
migrate_all

step "Link configs"
link_all

if [ -d "$DOTFILES_DIR/.git" ]; then
  run git -C "$DOTFILES_DIR" config core.hooksPath .githooks
fi

if [ "$OS" = darwin ]; then
  step "macOS desktop"
  setup_macos
fi

step "Login shell"
ensure_zsh_login_shell

step "Done"
if [ "$DRY_RUN" = 1 ]; then
  info "Dry run finished. Run without --dry-run to apply."
  exit 0
fi
[ -d "$BACKUP_DIR" ] && info "Originals backed up in $(tilde "$BACKUP_DIR")"
[ -n "$MIGRATED_FILES" ] && info "Your personal settings now live in:$MIGRATED_FILES"
if [ "$SECRET_BLOCKS" -gt 0 ]; then
  warn "$SECRET_BLOCKS block(s) look like credentials. They stay only in your .local files (chmod 600),"
  warn "but consider moving them to a secret store (Keychain, 1Password, ~/.aws/credentials)."
fi
info "Undo everything from this run:  $(tilde "$DOTFILES_DIR")/install.sh --restore"
info "Open a new terminal to load the new config."
