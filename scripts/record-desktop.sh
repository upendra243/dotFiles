#!/usr/bin/env bash
# Turn a screen recording into a small, silent GIF and MP4 for the README.
#
#   1. Record: macOS cmd+shift+5 (or `wf-recorder -f desktop.mp4` on Sway). Keep it under 30s.
#   2. scripts/record-desktop.sh ~/Desktop/Screen\ Recording.mov [name]
#
# Writes docs/assets/<name>.mp4 (no audio) and docs/assets/<name>.gif (1280px wide, 15fps).
set -euo pipefail
in=${1:?usage: record-desktop.sh <recording> [name]}
name=${2:-desktop}
command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg not found: brew bundle --file=packages/Brewfile.demo" >&2; exit 1; }
cd "$(git rev-parse --show-toplevel)"
mkdir -p docs/assets
out="docs/assets/$name"

ffmpeg -y -loglevel error -i "$in" -an -vf "scale=1280:-2,fps=30" -c:v libx264 -crf 28 -preset slow \
  -pix_fmt yuv420p -movflags +faststart "$out.mp4"
ffmpeg -y -loglevel error -i "$in" -an \
  -vf "fps=15,scale=1280:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5" \
  "$out.gif"
ls -lh "$out.mp4" "$out.gif"
echo "Check that nothing personal is visible (notifications, file names, URLs) before committing."
