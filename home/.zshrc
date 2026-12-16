# ~/.zshrc - interactive shell (managed by dotfiles; generic, safe to share).
#
# Load order:
#   1. ~/.config/zsh/*.zsh       shared modules (options, aliases, prompt, ...)
#   2. ~/.config/zsh/os/<os>.zsh macOS- or Linux-only bits
#   3. completion, then ~/.config/zsh/post/*.zsh (things that must load last)
#   4. ~/.zshrc.local            THIS machine only: work PATHs, SSH aliases, tokens.
#                                Never committed. Loaded last, so it wins.

export DOTFILES_DIR=${${(%):-%x}:A:h:h}   # repo root, resolved through the symlink
ZSH_CONFIG_DIR=${XDG_CONFIG_HOME:-$HOME/.config}/zsh
ZSH_CACHE_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
[[ -d $ZSH_CACHE_DIR ]] || mkdir -p "$ZSH_CACHE_DIR"

for _f in "$ZSH_CONFIG_DIR"/*.zsh(N); do source "$_f"; done
case $OSTYPE in
  darwin*) _f=$ZSH_CONFIG_DIR/os/darwin.zsh ;;
  linux*)  _f=$ZSH_CONFIG_DIR/os/linux.zsh ;;
  *)       _f='' ;;
esac
[[ -n $_f && -r $_f ]] && source "$_f"
unset _f

# Full completion check at most once a day; otherwise reuse the cached dump (much faster).
# -i: skip insecure completion dirs silently instead of prompting (common on shared Linux boxes).
autoload -Uz compinit
_dump=$ZSH_CACHE_DIR/zcompdump
_stale=($_dump(N.mh+24))
if [[ ! -s $_dump || -n $_stale ]]; then
  compinit -i -d "$_dump"
else
  compinit -C -d "$_dump"
fi
unset _dump _stale

for _f in "$ZSH_CONFIG_DIR"/post/*.zsh(N); do source "$_f"; done
unset _f

[[ -r $HOME/.zshrc.local ]] && source "$HOME/.zshrc.local"
