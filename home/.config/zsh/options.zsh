# Shell options and history.

HISTFILE=${HISTFILE:-$HOME/.zsh_history}
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY       # save timestamps
setopt SHARE_HISTORY          # share history between open shells
setopt HIST_IGNORE_ALL_DUPS   # drop older duplicates
setopt HIST_IGNORE_SPACE      # " cmd" is not saved: handy for secrets
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY            # !! expands into the prompt instead of running

setopt AUTO_CD                # type a directory name to cd into it
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'   # case-insensitive completion
zstyle ':completion:*' menu select
