#!/usr/bin/env bash
# Fail if repo files contain personal data (this repo is public).
#
#   scripts/check-personal.sh           check tracked + new (non-ignored) files
#   scripts/check-personal.sh --staged  check what is about to be committed (pre-commit)
#
# Only file:line and the kind of match are printed, never the matched text,
# so CI logs don't leak what they found.
# A false positive can be allowed by putting "personal-check: allow" on that line.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

KINDS=(
  'email address'
  'home directory path'
  'IPv4 address'
  'AWS access key'
  'private key'
)
PATTERNS=(
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}'
  '(^|[^"})A-Za-z0-9_.]|[=( ]")/(Users|home)/[A-Za-z][A-Za-z0-9._-]*'
  '(^|[^0-9.])([0-9]{1,3}\.){3}[0-9]{1,3}([^0-9.]|$)'
  'AKIA[0-9A-Z]{16}'
  '-----BEGIN [A-Z ]*PRIVATE KEY'
)
ALLOW='noreply@|users\.noreply\.github\.com|@example\.(com|org|net)|/Users/Shared|/home/linuxbrew|127\.0\.0\.1|0\.0\.0\.0|personal-check: allow'
SELF='scripts/check-personal.sh'

mode=${1:-all}
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
failed=0

check_file() { # $1 = display name, $2 = file with the content
  local i lines line
  for i in "${!PATTERNS[@]}"; do
    lines=$(grep -nEI -- "${PATTERNS[$i]}" "$2" | grep -Ev -- "$ALLOW" | cut -d: -f1 || true)
    for line in $lines; do
      printf '  %s:%s  %s\n' "$1" "$line" "${KINDS[$i]}"
      failed=1
    done
  done
}

if [ "$mode" = --staged ]; then
  files=$(git diff --cached --name-only --diff-filter=ACMR)
else
  files=$(git ls-files --cached --others --exclude-standard)
fi

while IFS= read -r f; do
  [ -n "$f" ] && [ "$f" != "$SELF" ] || continue
  if [ "$mode" = --staged ]; then
    git show ":$f" >"$tmp" 2>/dev/null || continue
    check_file "$f" "$tmp"
  elif [ -f "$f" ]; then
    check_file "$f" "$f"
  fi
done <<EOF
$files
EOF

if [ "$failed" = 1 ]; then
  echo "Personal data found (see above). Keep it in your *.local files instead." >&2
  echo "If it's a false positive, add 'personal-check: allow' to that line." >&2
  exit 1
fi
echo "personal-check: clean"
