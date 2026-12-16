# ~/.zshenv - read by every zsh. Linked on Linux only (managed by dotfiles; generic, safe to share).
# Debian/Ubuntu's /etc/zsh/zshrc runs compinit before ~/.zshrc. Ours runs it with a daily cache,
# so skip the global one: faster startup, and no prompts about insecure directories.
skip_global_compinit=1

[[ -r $HOME/.zshenv.local ]] && source "$HOME/.zshenv.local"
