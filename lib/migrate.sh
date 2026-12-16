# shellcheck shell=bash
# Move personal settings from existing rc files into *.local files.
#
# The repo only ever ships generic config. Anything machine- or person-specific
# (PATH tweaks, work aliases, SSH hosts, tokens) ends up in files git never sees:
#
#   ~/.zshrc     -> ~/.zshrc.local
#   ~/.zprofile  -> ~/.zprofile.local
#   ~/.zshenv    -> ~/.zshenv.local       (Linux only; macOS keeps its own ~/.zshenv)
#   ~/.profile   -> ~/.zprofile.local     (only when switching from bash; it's POSIX sh)
#   ~/.bashrc, ~/.bash_profile -> ~/.zshrc.local   (interactive mode only; bash syntax may differ)
#   ~/.gitconfig -> ~/.gitconfig.local    (copied as-is; name/email/credentials)
#
# Data only flows repo -> machine. Nothing here ever writes into the repo.

MIGRATE_MODE=${MIGRATE_MODE:-}   # auto | interactive | skip
MIGRATED_FILES=''
SECRET_BLOCKS=0

# Variable names / values that look like credentials.
SECRET_RE='[A-Za-z_]*(TOKEN|SECRET|PASSWORD|PASSWD|PASSPHRASE|API_?KEY|ACCESS_?KEY|PRIVATE_?KEY|CREDENTIALS?)[A-Za-z_]*=|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_|xox[abposr]-|sk-[A-Za-z0-9_-]{20,}|glpat-|-----BEGIN [A-Z ]*PRIVATE KEY'

looks_secret() { grep -Eiq -- "$SECRET_RE" "$1"; }
has_code() { grep -Evq '^[[:space:]]*(#|$)' "$1"; }

# Files that would be migrated on this machine (existing and not already ours).
migration_sources() {
  local f
  for f in .zshrc .zprofile .gitconfig; do
    [ -f "$HOME/$f" ] && ! is_ours "$HOME/$f" && printf '%s\n' "$HOME/$f"
  done
  if [ "$OS" = linux ] && [ -f "$HOME/.zshenv" ] && ! is_ours "$HOME/.zshenv"; then
    printf '%s\n' "$HOME/.zshenv"
  fi
  if [ "${SHELL##*/}" = bash ]; then
    for f in .profile .bash_profile .bashrc; do
      [ -f "$HOME/$f" ] && printf '%s\n' "$HOME/$f"
    done
  fi
  return 0
}

choose_migrate_mode() {
  [ -n "$MIGRATE_MODE" ] && return 0
  MIGRATE_MODE=auto
  can_prompt || return 0
  info "Personal settings found in these files are moved to *.local files (never tracked by git):"
  info "  auto        - keep everything the repo doesn't already provide (recommended)"
  info "  interactive - review each block: keep it in the .local file, or skip it"
  info "  skip        - migrate nothing (originals are still in the backup)"
  prompt_line "    Migration mode [A]uto / [i]nteractive / [s]kip: "
  case "$REPLY" in
    [Ii]*) MIGRATE_MODE=interactive ;;
    [Ss]*) MIGRATE_MODE=skip ;;
    *) MIGRATE_MODE=auto ;;
  esac
}

# Show a block with credential values masked.
show_block() {
  local l
  printf '    %s┌── %s%s\n' "$C_DIM" "$2" "$C_RESET"
  while IFS= read -r l || [ -n "$l" ]; do
    if printf '%s' "$l" | grep -Eiq -- "$SECRET_RE"; then
      case "$l" in *=*) l="${l%%=*}=****" ;; *) l='**** (masked)' ;; esac
    fi
    printf '    %s│%s %s\n' "$C_DIM" "$C_RESET" "$l"
  done <"$1"
  printf '    %s└──%s\n' "$C_DIM" "$C_RESET"
}

write_local() {
  local dest=$1 src=$2 body=$3 verb=$4
  if [ "$DRY_RUN" = 1 ]; then
    info "[dry-run] would write to $(tilde "$dest")"
    return 0
  fi
  if [ ! -e "$dest" ]; then
    {
      printf '# %s - settings for THIS machine only.\n' "$(tilde "$dest")"
      printf '# Loaded by the dotfiles config, but never part of the repo. Do not commit it.\n'
    } >"$dest"
    manifest_add local "$dest" created
  fi
  {
    printf '\n# --- %s %s on %s' "$verb" "$(tilde "$src")" "$(date '+%Y-%m-%d %H:%M')"
    [ "$verb" = 'migrated from' ] && printf ' (original: %s)' "$(tilde "$(backup_location "$src")")"
    printf ' ---\n'
    cat "$body"
  } >>"$dest"
  chmod 600 "$dest"
}

# After a --restore and a fresh install, the .local file already holds these
# settings. Don't append them twice unless asked to.
skip_if_already_migrated() {
  local src=$1 dest=$2
  [ -f "$dest" ] && grep -Fq " $(tilde "$src") on " "$dest" || return 1
  if ask_yn "$(tilde "$dest") already has settings from $(tilde "$src"). Migrate again (may duplicate)?" n; then
    return 1
  fi
  info "$(tilde "$src"): skipped, already migrated into $(tilde "$dest")"
  return 0
}

# migrate_rc SRC DEST MODE VERB
migrate_rc() {
  local src=$1 dest=$2 mode=$3 verb=${4:-migrated from}
  local tmp b label secret answer all='' kept=0 skipped=0 notes=0 covered n=0 total
  skip_if_already_migrated "$src" "$dest" && return 0
  tmp=$(mktemp -d)
  awk -v outdir="$tmp" -f "$DOTFILES_DIR/lib/split-blocks.awk" "$src"
  covered=$(wc -l <"$tmp/covered" | tr -d ' ')
  : >"$tmp/body"
  total=$(find "$tmp" -name '[0-9]*' | wc -l | tr -d ' ')

  for b in "$tmp"/[0-9]*; do
    [ -f "$b" ] || continue
    n=$((n + 1))
    if ! has_code "$b"; then notes=$((notes + 1)); continue; fi
    secret=0
    looks_secret "$b" && secret=1

    answer=${all:-k}
    if [ "$mode" = interactive ] && [ -z "$all" ]; then
      label="$(tilde "$src") block $n/$total"
      [ "$secret" = 1 ] && label="$label  ${C_YELLOW}(looks like a secret - values masked)${C_RESET}"
      show_block "$b" "$label"
      prompt_line "    Keep in $(tilde "$dest")? [k]eep / [s]kip / [K]eep all rest / [S]kip all rest: "
      case "$REPLY" in
        K) all=k; answer=k ;;
        S) all=s; answer=s ;;
        [Ss]*) answer=s ;;
        *) answer=k ;;
      esac
    fi

    if [ "$answer" = k ]; then
      cat "$b" >>"$tmp/body"
      printf '\n' >>"$tmp/body"
      kept=$((kept + 1))
      [ "$secret" = 1 ] && SECRET_BLOCKS=$((SECRET_BLOCKS + 1))
    else
      skipped=$((skipped + 1))
    fi
  done

  if [ "$kept" -gt 0 ]; then
    write_local "$dest" "$src" "$tmp/body" "$verb"
    MIGRATED_FILES="$MIGRATED_FILES $(tilde "$dest")"
  fi
  ok "$(tilde "$src"): $kept block(s) -> $(tilde "$dest"), $skipped skipped, $covered line(s) already provided by the repo, $notes comment-only block(s) left in backup"
  rm -rf "$tmp"
}

migrate_gitconfig() {
  local src="$HOME/.gitconfig" dest="$HOME/.gitconfig.local" tmp
  if [ -f "$src" ] && ! is_ours "$src"; then
    skip_if_already_migrated "$src" "$dest" && return 0
    tmp=$(mktemp)
    # Drop any include of .gitconfig.local itself to avoid an include loop.
    grep -v 'gitconfig\.local' "$src" >"$tmp" || true
    write_local "$dest" "$src" "$tmp" 'migrated from'
    rm -f "$tmp"
    [ "$DRY_RUN" = 1 ] || MIGRATED_FILES="$MIGRATED_FILES $(tilde "$dest")"
    ok "$(tilde "$src") -> $(tilde "$dest") (identity, credentials, url rewrites kept as-is)"
  fi
}

# Ask for git name/email if no config provides them.
ensure_git_identity() {
  local dest="$HOME/.gitconfig.local" old="$HOME/.gitconfig" name email
  name=$(git config -f "$dest" user.name 2>/dev/null || true)
  email=$(git config -f "$dest" user.email 2>/dev/null || true)
  [ -n "$name" ] && [ -n "$email" ] && return 0
  # Carry the identity over from the old ~/.gitconfig even when migration was skipped,
  # otherwise commits break once ~/.gitconfig becomes the generic repo version.
  if [ -f "$old" ] && ! is_ours "$old"; then
    [ -n "$name" ] || name=$(git config -f "$old" user.name 2>/dev/null || true)
    [ -n "$email" ] || email=$(git config -f "$old" user.email 2>/dev/null || true)
  fi
  [ -n "$name" ] || { prompt_line "    Git name (for commits): "; name=$REPLY; }
  [ -n "$email" ] || { prompt_line "    Git email (for commits): "; email=$REPLY; }
  if [ -z "$name" ] || [ -z "$email" ]; then
    warn "git user.name/user.email not set. Add them to ~/.gitconfig.local later."
    return 0
  fi
  if [ "$DRY_RUN" = 1 ]; then info "[dry-run] would make sure your git name/email are in $(tilde "$dest")"; return 0; fi
  [ -e "$dest" ] || manifest_add local "$dest" created
  git config -f "$dest" user.name "$name"
  git config -f "$dest" user.email "$email"
  chmod 600 "$dest"
  ok "git identity saved to $(tilde "$dest")"
}

migrate_all() {
  local sources f
  sources=$(migration_sources)
  if [ -z "$sources" ]; then
    info "Nothing to migrate."
  else
    for f in $sources; do info "found $(tilde "$f")"; done
    choose_migrate_mode
    if [ "$MIGRATE_MODE" = skip ]; then
      info "Skipping migration. Originals will be in $(tilde "$BACKUP_DIR")."
    else
      for f in $sources; do
        case "${f##*/}" in
          .zshrc) migrate_rc "$f" "$HOME/.zshrc.local" "$MIGRATE_MODE" ;;
          .zprofile) migrate_rc "$f" "$HOME/.zprofile.local" "$MIGRATE_MODE" ;;
          .zshenv) migrate_rc "$f" "$HOME/.zshenv.local" "$MIGRATE_MODE" ;;
          .profile) migrate_rc "$f" "$HOME/.zprofile.local" "$MIGRATE_MODE" 'copied from' ;;
          .bashrc | .bash_profile)
            if [ "$MIGRATE_MODE" = interactive ]; then
              migrate_rc "$f" "$HOME/.zshrc.local" interactive 'copied from'
            else
              info "$(tilde "$f") left untouched (bash syntax). Re-run with --migrate interactive to pick blocks from it."
            fi
            ;;
          .gitconfig) migrate_gitconfig ;;
        esac
      done
    fi
  fi
  ensure_git_identity
}
