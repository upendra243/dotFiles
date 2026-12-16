# zsh plugins, loaded from wherever the package manager installed them
# (Homebrew, /usr/share on Debian/Ubuntu/Fedora, /usr/share/zsh/plugins on Arch).
# No plugin manager: nothing to update, nothing slow at startup.

zsh_plugin() {
  local name=$1 dir
  for dir in ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share/$name} /usr/share/zsh/plugins/$name /usr/share/$name; do
    if [[ -r $dir/$name.zsh ]]; then
      source "$dir/$name.zsh"
      return 0
    fi
  done
  return 1
}

# Fish-like suggestions from history. Accept with → or Ctrl-Space.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#565f89'
if zsh_plugin zsh-autosuggestions; then
  bindkey -M viins '^ ' autosuggest-accept
fi

# zsh-syntax-highlighting must load last; see ~/.config/zsh/post/.
