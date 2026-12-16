#!/usr/bin/env bash
# Refresh all workspace items at once: one aerospace call, one sketchybar call.
# Shown: the focused workspace (highlighted) and any workspace with windows.
CONFIG_DIR=${CONFIG_DIR:-$HOME/.config/sketchybar}
# shellcheck source=../colors.sh
source "$CONFIG_DIR/colors.sh"
# shellcheck source=icon_map.sh
source "$CONFIG_DIR/plugins/icon_map.sh"

command -v aerospace >/dev/null 2>&1 || exit 0
focused=${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}
windows=$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null) || exit 0

args=()
for sid in 1 2 3 4 5 6 7 8 9; do
  icons=''
  while IFS= read -r app; do
    [ -n "$app" ] && icons="$icons $(icon_for "$app")"
  done <<EOF
$(printf '%s\n' "$windows" | awk -F'|' -v s="$sid" '$1 == s { print $2 }' | sort -u)
EOF
  if [ "$sid" = "$focused" ]; then
    args+=(--set "space.$sid" drawing=on background.drawing=on icon.color="$ACCENT" label.color="$FG" label="${icons# }")
  elif [ -n "$icons" ]; then
    args+=(--set "space.$sid" drawing=on background.drawing=off icon.color="$FG_DIM" label.color="$FG_DIM" label="${icons# }")
  else
    args+=(--set "space.$sid" drawing=off)
  fi
done

sketchybar "${args[@]}"
