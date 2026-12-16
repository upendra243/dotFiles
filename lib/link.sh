# shellcheck shell=bash
# Symlink everything under home/ into $HOME.
#
#   home/.zshrc            -> ~/.zshrc
#   home/.config/<app>/    -> ~/.config/<app>   (whole directory, so edits land in the repo)
#                             ($XDG_CONFIG_HOME/<app> when that is set, since that's where tools look)
#
# Other entries already in ~/.config are left alone.

# Entries that only make sense on one OS. On macOS ~/.zshenv is left alone.
DARWIN_ONLY=' aerospace sketchybar borders karabiner '
LINUX_ONLY=' sway waybar fuzzel mako keyd .zshenv '

skip_for_os() {
  case "$OS" in
    darwin) case "$LINUX_ONLY" in *" $1 "*) return 0 ;; esac ;;
    linux) case "$DARWIN_ONLY" in *" $1 "*) return 0 ;; esac ;;
  esac
  return 1
}

# Print "src<TAB>dst" for every link we manage.
link_targets() {
  local src name
  for src in "$DOTFILES_DIR"/home/.[!.]* "$DOTFILES_DIR"/home/*; do
    [ -e "$src" ] || continue
    name=${src##*/}
    [ "$name" = .config ] && continue
    skip_for_os "$name" && continue
    printf '%s\t%s\n' "$src" "$HOME/$name"
  done
  for src in "$DOTFILES_DIR"/home/.config/* "$DOTFILES_DIR"/home/.config/.[!.]*; do
    [ -e "$src" ] || continue
    name=${src##*/}
    skip_for_os "$name" && continue
    printf '%s\t%s\n' "$src" "${XDG_CONFIG_HOME:-$HOME/.config}/$name"
  done
}

link_one() {
  local src=$1 dst=$2
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    info "$(tilde "$dst") already linked"
    return 0
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup_path "$dst"
  fi
  run mkdir -p "$(dirname "$dst")"
  run ln -s "$src" "$dst"
  manifest_add link "$dst" "$src"
  ok "linked $(tilde "$dst")"
}

link_all() {
  local src dst
  while IFS="$TAB" read -r src dst; do
    link_one "$src" "$dst"
  done <<EOF
$(link_targets)
EOF
}
