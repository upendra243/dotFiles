# Prompt. Uses starship when installed (added in Phase 1); otherwise a
# dependency-free two-line prompt:
#   user@dir
#   (branch) %

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
  return
fi

autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats '(%b) '
zstyle ':vcs_info:git:*' actionformats '(%b|%a) '
precmd_functions+=(vcs_info)
setopt PROMPT_SUBST
PROMPT=$'%F{cyan}%n%f@%F{green}%1~%f\n%F{yellow}${vcs_info_msg_0_}%f%(?..%F{red})%#%f '
