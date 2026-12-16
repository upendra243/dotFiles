# Modern CLI tools. Every block is skipped when the tool isn't installed,
# so the shell still works on a bare machine.

# Debian/Ubuntu ship these under different names.
(( $+commands[batcat] && ! $+commands[bat] )) && alias bat=batcat
(( $+commands[fdfind] && ! $+commands[fd] )) && alias fd=fdfind
_has() { (( $+commands[$1] )) || (( $+aliases[$1] )); }

if (( $+commands[nvim] )); then
  alias vim=nvim vi=nvim
fi

if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -la --git --group-directories-first --icons=auto'
  alias la='eza -a --group-directories-first --icons=auto'
  alias lt='eza --tree --level=2 --icons=auto'
fi

if _has bat; then
  export BAT_THEME=ansi                 # follow the terminal's Tokyo Night palette
  alias cat='bat --paging=never --style=plain'
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT='-c'
fi

if (( $+commands[fzf] )); then
  export FZF_DEFAULT_OPTS="--height 40% --layout reverse --border rounded --info inline-right \
--color=bg+:#292e42,bg:-1,border:#414868,fg:#c0caf5,header:#7aa2f7,hl:#7dcfff,hl+:#7dcfff \
--color=info:#565f89,marker:#9ece6a,pointer:#bb9af7,prompt:#7aa2f7,spinner:#bb9af7"
  if _has fd; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi
  # Ctrl-R history, Ctrl-T files, Alt-C cd. fzf >= 0.48 ships its own integration.
  # Key bindings need a terminal; skip them in scripts and CI (fzf warns about zle there).
  if [[ ! -t 0 ]]; then
    :
  elif fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  elif [[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh
  fi
fi

# z <part-of-dir> jumps to frequent directories; zi picks with fzf.
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

# Side-by-side, syntax-highlighted git diffs.
(( $+commands[delta] )) && export GIT_PAGER=delta

(( $+commands[lazygit] )) && alias lg=lazygit

# y: file manager that cds into the directory you quit in.
if (( $+commands[yazi] )); then
  y() {
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXX)
    yazi "$@" --cwd-file="$tmp"
    cwd=$(<"$tmp")
    [[ -n $cwd && $cwd != $PWD ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

unfunction _has
