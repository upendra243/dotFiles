# ~/.zprofile - login shell environment (managed by dotfiles; generic, safe to share).
# Machine-specific environment goes in ~/.zprofile.local (never committed).

# Homebrew (macOS Apple Silicon / Intel, Linuxbrew). Same result as `eval "$(brew shellenv)"`
# without starting a process on every login shell (~100ms).
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
  if [[ -x $_brew ]]; then
    export HOMEBREW_PREFIX=${_brew:h:h}
    export HOMEBREW_CELLAR=$HOMEBREW_PREFIX/Cellar
    if [[ -d $HOMEBREW_PREFIX/Homebrew ]]; then
      export HOMEBREW_REPOSITORY=$HOMEBREW_PREFIX/Homebrew
    else
      export HOMEBREW_REPOSITORY=$HOMEBREW_PREFIX
    fi
    path=("$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" $path)
    fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
    export INFOPATH=$HOMEBREW_PREFIX/share/info:${INFOPATH:-}
    break
  fi
done
unset _brew

export DOTFILES_DIR=${${(%):-%x}:A:h:h}   # repo root, resolved through the symlink

typeset -U path PATH
path=("$HOME/.local/bin"(N/) "$HOME/bin"(N/) "$DOTFILES_DIR/bin"(N/) $path)

export EDITOR=vim
(( $+commands[nvim] )) && EDITOR=nvim
export VISUAL=$EDITOR
export PAGER=${PAGER:-less}
export LESS='-R -F -i'

[[ -r $HOME/.zprofile.local ]] && source "$HOME/.zprofile.local"
