# shellcheck shell=bash
# Backups and restore.
#
# Every install run that changes something gets its own directory:
#   ~/.dotfiles-backup/<timestamp>/
#     files/...        originals that were moved out of the way (paths relative to $HOME)
#     manifest.tsv     one line per action:  kind <TAB> target <TAB> detail
#                        backup  ~/.zshrc  <backup copy>
#                        link    ~/.zshrc  <repo file it points to>
#                        local   ~/.zshrc.local  (created/appended by migration; never deleted)
#                        script  <restore script>  (macOS defaults: run on restore)
#                        service sketchybar        (brew service: stopped on restore)

BACKUP_ROOT=${DOTFILES_BACKUP_ROOT:-$HOME/.dotfiles-backup}
RUN_ID=${RUN_ID:-$(timestamp)}
BACKUP_DIR="$BACKUP_ROOT/$RUN_ID"
TAB=$(printf '\t')

ensure_backup_dir() {
  [ "$DRY_RUN" = 1 ] && return 0
  [ -d "$BACKUP_DIR" ] || { mkdir -p "$BACKUP_DIR/files" && chmod 700 "$BACKUP_ROOT" "$BACKUP_DIR"; }
}

manifest_add() {
  [ "$DRY_RUN" = 1 ] && return 0
  ensure_backup_dir
  printf '%s\t%s\t%s\n' "$1" "$2" "$3" >>"$BACKUP_DIR/manifest.tsv"
}

backup_location() { printf '%s/files/%s' "$BACKUP_DIR" "${1#"$HOME"/}"; }

# Move an existing file/dir/symlink out of the way, preserving its path.
backup_path() {
  local target=$1 dest
  dest=$(backup_location "$target")
  ensure_backup_dir
  run mkdir -p "$(dirname "$dest")"
  run mv "$target" "$dest"
  manifest_add backup "$target" "$dest"
  info "backed up $(tilde "$target") -> $(tilde "$dest")"
}

list_backups() {
  local d found=0
  for d in "$BACKUP_ROOT"/*/; do
    [ -f "$d/manifest.tsv" ] || continue
    found=1
    d=${d%/}
    printf '  %s  (%s actions)\n' "${d##*/}" "$(wc -l <"$d/manifest.tsv" | tr -d ' ')"
  done
  [ "$found" = 1 ] || info "No backups found in $(tilde "$BACKUP_ROOT")."
}

latest_backup_id() {
  local d last=''
  for d in "$BACKUP_ROOT"/*/; do
    d=${d%/}
    case "$d" in *.restored) continue ;; esac
    [ -f "$d/manifest.tsv" ] && last=${d##*/}
  done
  printf '%s' "$last"
}

# Undo one install run: remove the links it created and move originals back.
restore_one() {
  local dir="$BACKUP_ROOT/$1" kind target detail
  [ -f "$dir/manifest.tsv" ] || die "No backup manifest in $(tilde "$dir")."
  step "Restoring run $1"

  while IFS="$TAB" read -r kind target detail; do
    [ "$kind" = link ] || continue
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$detail" ]; then
      run rm "$target"
      ok "removed link $(tilde "$target")"
    fi
  done <"$dir/manifest.tsv"

  while IFS="$TAB" read -r kind target detail; do
    case "$kind" in
      backup)
        if [ -e "$target" ] || [ -L "$target" ]; then
          warn "$(tilde "$target") exists again, left untouched (original kept at $(tilde "$detail"))"
        elif [ -e "$detail" ] || [ -L "$detail" ]; then
          run mkdir -p "$(dirname "$target")"
          run mv "$detail" "$target"
          ok "restored $(tilde "$target")"
        fi
        ;;
      local)
        info "kept $(tilde "$target") (holds your migrated settings; delete it yourself if unwanted)"
        ;;
      script)
        if [ -f "$target" ]; then run bash "$target" && ok "restored $detail"; fi
        ;;
      service)
        command -v brew >/dev/null 2>&1 && run brew services stop "$target" >/dev/null && ok "stopped $target"
        ;;
    esac
  done <"$dir/manifest.tsv"

  run mv "$dir" "$dir.restored"
}

restore_backups() {
  local id=${1:-}
  if [ "$id" = all ]; then
    while id=$(latest_backup_id) && [ -n "$id" ]; do restore_one "$id"; [ "$DRY_RUN" = 1 ] && break; done
  else
    [ -n "$id" ] || id=$(latest_backup_id)
    [ -n "$id" ] || die "Nothing to restore in $(tilde "$BACKUP_ROOT")."
    restore_one "$id"
  fi
}
