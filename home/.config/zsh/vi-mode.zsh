# Vim keys on the command line.
#   Esc or jj  -> normal mode (block cursor)      v (normal) -> edit command in $EDITOR
#   Ctrl-A/E   -> start/end of line                Ctrl-P/N   -> history search by prefix

bindkey -v
KEYTIMEOUT=20                      # 200ms: enough to type "jj", short enough for Esc
bindkey -M viins 'jj' vi-cmd-mode

bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^P' up-line-or-search
bindkey -M viins '^N' down-line-or-search
bindkey -M viins '^W' backward-kill-word
bindkey -M viins '^?' backward-delete-char   # backspace past the insert point
bindkey -M viins '^H' backward-delete-char

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'v' edit-command-line

# Beam cursor in insert mode, block in normal mode. Hooks coexist with starship's.
_vi_cursor_shape() {
  if [[ $KEYMAP == vicmd ]]; then print -n '\e[2 q'; else print -n '\e[6 q'; fi
}
autoload -Uz add-zle-hook-widget
add-zle-hook-widget keymap-select _vi_cursor_shape
add-zle-hook-widget line-init _vi_cursor_shape
