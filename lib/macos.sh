# shellcheck shell=bash
# macOS desktop: system defaults and background services.
# Everything here is per-user: `defaults` writes to your own preferences, and
# brew services adds LaunchAgents to ~/Library/LaunchAgents.
# Non-interactive runs (--yes, CI) never change these: the answer defaults to "no".

interactive_default() { if can_prompt; then echo y; else echo n; fi; }

apply_macos_defaults() {
  local restore="$BACKUP_DIR/macos-defaults-restore.sh"
  ask_yn "Apply macOS defaults (auto-hide Dock and menu bar, fast key repeat, fewer animations)? Old values are saved for --restore." "$(interactive_default)" ||
    { info "Skipped. Run macos/defaults.sh any time."; return 0; }
  if [ "$DRY_RUN" = 1 ]; then
    info "[dry-run] would run macos/defaults.sh and save old values to $(tilde "$restore")"
    return 0
  fi
  ensure_backup_dir
  "$DOTFILES_DIR/macos/defaults.sh" --restore-script "$restore"
  manifest_add script "$restore" "macOS defaults"
  ok "macOS defaults applied"
}

start_desktop_services() {
  local svc
  command -v brew >/dev/null 2>&1 || return 0
  [ -d /Applications/AeroSpace.app ] || command -v sketchybar >/dev/null 2>&1 || return 0
  ask_yn "Start AeroSpace, SketchyBar and borders now (they also start at login)?" "$(interactive_default)" || return 0
  for svc in sketchybar borders; do
    if command -v "$svc" >/dev/null 2>&1; then
      run brew services start "$svc" && manifest_add service "$svc" "brew services"
    fi
  done
  if [ -d /Applications/AeroSpace.app ]; then
    run open -a AeroSpace
    info "AeroSpace needs Accessibility access: System Settings > Privacy & Security > Accessibility."
  fi
}

setup_macos() {
  apply_macos_defaults
  start_desktop_services
}
