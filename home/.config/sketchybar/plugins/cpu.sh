#!/usr/bin/env bash
# Total CPU load across all cores. ps is far cheaper than top -l.
cpu=$(ps -A -o %cpu= | awk -v n="$(sysctl -n hw.ncpu)" '{ s += $1 } END { printf "%.0f", s / n }')
sketchybar --set "$NAME" label="${cpu}%"
