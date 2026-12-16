#!/usr/bin/env bash
# Render the terminal demo GIFs in docs/assets from the vhs tapes in docs/demos.
# Needs vhs and ffmpeg: brew bundle --file=packages/Brewfile.demo
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
command -v vhs >/dev/null 2>&1 || { echo "vhs not found: brew bundle --file=packages/Brewfile.demo" >&2; exit 1; }
mkdir -p docs/assets
for tape in docs/demos/*.tape; do
  echo "==> $tape"
  vhs "$tape"
done
ls -lh docs/assets
