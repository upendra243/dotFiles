#!/usr/bin/env bash
CONFIG_DIR=${CONFIG_DIR:-$HOME/.config/sketchybar}
# shellcheck source=../colors.sh
source "$CONFIG_DIR/colors.sh"

info=$(pmset -g batt)
pct=$(printf '%s' "$info" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')
if [ -z "$pct" ]; then                       # desktop Mac: no battery
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

color=$FG
case "$pct" in
  100 | 9[0-9]) icon=󰁹 ;;
  [7-8][0-9]) icon=󰂁 ;;
  [5-6][0-9]) icon=󰁿 ;;
  [3-4][0-9]) icon=󰁽 ;;
  [2][0-9]) icon=󰁻 ;;
  *) icon=󰁺 color=$RED ;;
esac
printf '%s' "$info" | grep -q 'AC Power' && icon=󰂄 color=$GREEN

sketchybar --set "$NAME" drawing=on icon="$icon" icon.color="$color" label="${pct}%"
