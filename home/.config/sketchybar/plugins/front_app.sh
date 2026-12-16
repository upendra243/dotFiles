#!/usr/bin/env bash
CONFIG_DIR=${CONFIG_DIR:-$HOME/.config/sketchybar}
# shellcheck source=icon_map.sh
source "$CONFIG_DIR/plugins/icon_map.sh"

if [ "$SENDER" = front_app_switched ]; then
  sketchybar --set "$NAME" label="$INFO" icon="$(icon_for "$INFO")"
fi
