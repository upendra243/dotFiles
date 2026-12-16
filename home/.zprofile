# ~/.zprofile - login shell environment (managed by dotfiles; generic, safe to share).
# Machine-specific environment goes in ~/.zprofile.local (never committed).

# Homebrew (macOS Apple Silicon / Intel, Linuxbrew)
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
  if [[ -x $_brew ]]; then eval "$("$_brew" shellenv)"; break; fi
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
