#!/usr/bin/env bash
# Install -> migrate -> load -> restore, in a throwaway HOME. Used by CI; safe to run locally.
#   scripts/ci-install-test.sh
# Failures are printed as GitHub annotations (::error::), which are visible on the run
# page without signing in.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1

work=$(mktemp -d)
export HOME="$work/home"
unset XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME
mkdir -p "$HOME"
log="$work/install.log"

fail() {
  local msg="$1" detail=''
  [ -f "$log" ] && detail=$(tail -n 15 "$log" | sed 's/%/%25/g' | awk '{printf "%s%%0A", $0}')
  echo "::error title=install test::${msg}%0A${detail}"
  echo "FAIL: $msg" >&2
  exit 1
}
check() { local msg=$1; shift; "$@" || fail "$msg"; }

printf 'export FOO=bar\n\nexport MY_API_TOKEN=xyz\n' >"$HOME/.zshrc"
printf '[user]\n\tname = Test\n\temail = test@example.com\n' >"$HOME/.gitconfig"

./install.sh --yes --no-packages >"$log" 2>&1 || fail "install.sh exited with $?"

for f in .zshrc .zprofile .gitconfig .vimrc .config/zsh .config/nvim .config/tmux .config/ghostty .config/starship.toml; do
  check "missing link ~/$f" test -L "$HOME/$f"
done
case "$(uname -s)" in
  Darwin) check "aerospace not linked" test -L "$HOME/.config/aerospace"
          check "sway linked on macOS" test ! -e "$HOME/.config/sway" ;;
  *)      check "sway not linked" test -L "$HOME/.config/sway"
          check "aerospace linked on Linux" test ! -e "$HOME/.config/aerospace" ;;
esac

check ".zshrc not migrated to .zshrc.local" grep -q 'FOO=bar' "$HOME/.zshrc.local"
check "secret not kept in .zshrc.local" grep -q 'MY_API_TOKEN' "$HOME/.zshrc.local"
check ".zshrc.local is not private (600)" test "$(ls -l "$HOME/.zshrc.local" | cut -c1-10)" = "-rw-------"
email=$(git config --global --includes user.email || true)
check "git identity not carried over (got '$email')" test "$email" = test@example.com

zsh_err="$work/zsh.err"
zsh -ic 'test "$FOO" = bar' 2>"$zsh_err" || { cat "$zsh_err" >>"$log"; fail "zsh did not load ~/.zshrc.local"; }
if [ -s "$zsh_err" ]; then
  cat "$zsh_err" >>"$log"
  fail "zsh printed errors on startup"
fi

./install.sh --restore >>"$log" 2>&1 || fail "install.sh --restore exited with $?"
check "restore left ~/.zshrc as a link" test ! -L "$HOME/.zshrc"
check "restore lost the original ~/.zshrc" grep -q 'FOO=bar' "$HOME/.zshrc"

echo "install test passed"
