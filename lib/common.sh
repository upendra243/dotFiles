# shellcheck shell=bash
# Shared helpers for install.sh.
# Keep this compatible with bash 3.2 (the /bin/bash that ships with macOS):
# no associative arrays, no mapfile, no ${var,,}.

: "${DOTFILES_DIR:?DOTFILES_DIR must be set}"
DRY_RUN=${DRY_RUN:-0}
ASSUME_YES=${ASSUME_YES:-0}
# Where interactive answers are read from. Tests may point this at a file.
DOTFILES_INPUT=${DOTFILES_INPUT:-/dev/tty}

if [ -t 1 ]; then
  C_RESET=$'\033[0m' C_BOLD=$'\033[1m' C_DIM=$'\033[2m'
  C_RED=$'\033[31m' C_GREEN=$'\033[32m' C_YELLOW=$'\033[33m' C_BLUE=$'\033[34m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_RED='' C_GREEN='' C_YELLOW='' C_BLUE=''
fi

step() { printf '\n%s==>%s %s%s%s\n' "$C_BLUE" "$C_RESET" "$C_BOLD" "$*" "$C_RESET"; }
info() { printf '    %s\n' "$*"; }
ok()   { printf '  %s✓%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '  %s!%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die()  { printf '  %s✗%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }

# Run a command, or only print it in dry-run mode.
run() {
  if [ "$DRY_RUN" = 1 ]; then
    printf '    %s[dry-run]%s %s\n' "$C_DIM" "$C_RESET" "$*"
  else
    "$@"
  fi
}

# Pretty-print a path relative to $HOME.
tilde() { case "$1" in "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;; *) printf '%s' "$1" ;; esac; }

timestamp() { date +%Y%m%d-%H%M%S; }

can_prompt() {
  [ "$ASSUME_YES" = 1 ] && return 1
  [ "$DOTFILES_INPUT" != /dev/tty ] && return 0
  (exec </dev/tty) 2>/dev/null
}

# Read one line of input into REPLY. Empty when we can't prompt.
prompt_line() {
  REPLY=''
  can_prompt || return 0
  if [ "$DOTFILES_INPUT" = /dev/tty ]; then
    printf '%s' "$1" >/dev/tty
    IFS= read -r REPLY </dev/tty || REPLY=''
  else
    printf '%s\n' "$1"
    IFS= read -r REPLY <&9 || REPLY=''
  fi
}

# ask_yn "Question?" y|n  -> returns 0 for yes. Non-interactive runs take the default.
ask_yn() {
  local def=${2:-n} hint='[y/N]'
  [ "$def" = y ] && hint='[Y/n]'
  prompt_line "    $1 $hint "
  case "${REPLY:-$def}" in [Yy]*) return 0 ;; *) return 1 ;; esac
}

detect_os() {
  case "$(uname -s)" in
    Darwin) OS=darwin ;;
    Linux) OS=linux ;;
    *) die "Unsupported OS: $(uname -s). Only macOS and Linux are supported." ;;
  esac
}

# Is $1 a symlink that points into this repo?
is_ours() {
  [ -L "$1" ] || return 1
  case "$(readlink "$1")" in "$DOTFILES_DIR"/*) return 0 ;; *) return 1 ;; esac
}
