# Troubleshooting

**Something broke after installing. How do I go back?**
`./install.sh --restore` undoes the latest run: links, backups, macOS defaults and services.
`./install.sh --restore all` undoes every run. `./install.sh --list-backups` shows what's there.

**Icons show as boxes or question marks.**
The terminal or bar isn't using a Nerd Font. On macOS: `brew install --cask font-jetbrains-mono-nerd-font`, then
restart Ghostty and `brew services restart sketchybar`. On Linux: re-run the installer's font step, or
`fc-list | grep -i "JetBrainsMono Nerd"` to check.

**SketchyBar workspace icons show text like `:default:`.**
Install the app icon font: `brew install --cask font-sketchybar-app-font`, then `sketchybar --reload`.

**AeroSpace keys do nothing.**
Enable AeroSpace in System Settings → Privacy & Security → Accessibility, then run `aerospace reload-config`.
Check the config with `aerospace config --get mode.main.binding --json` (TOML errors are shown in the
AeroSpace menu bar icon).

**`alt` + a letter types `ø`, `∆`... instead of a shortcut.**
Only keys AeroSpace binds are captured. In the terminal, Ghostty treats left Option as Alt; right Option still
types special characters.

**The workspace bar doesn't update.**
Is SketchyBar running (`brew services list`)? Test the hook with
`sketchybar --trigger aerospace_workspace_change`.

**Neovim shows errors on first start.**
The first launch installs plugins; wait for Lazy to finish and restart. Run `:checkhealth` and `:Lazy` to
see problems. LazyVim needs a recent Neovim, `git`, a C compiler (`xcode-select --install`), `rg`, `fd` and
`tree-sitter`.

**Ctrl-l doesn't clear the screen.**
`Ctrl h/j/k/l` move between panes. Use `prefix Ctrl-l` in tmux, or type `clear`.

**`jj` is slow to appear while typing.**
The shell waits up to 200ms after a `j` to see if a second one follows. Lower `KEYTIMEOUT` in
`~/.zshrc.local`, or remove the `jj` binding there with `bindkey -M viins -r jj`.

**My old prompt / oh-my-zsh is gone.**
The repo provides the prompt (starship), so migration drops old `PROMPT=`, oh-my-zsh and `compinit` lines.
The full original file is in `~/.dotfiles-backup/<timestamp>/files/.zshrc`.

**Startup feels slow.**
Profile it: `zsh -i -c 'zmodload zsh/zprof; source ~/.zshrc; zprof' | head -20`. The usual culprits are
tool init lines in `~/.zshrc.local` (nvm, pyenv, conda). Lazy-load them there.

**A commit is blocked by the pre-commit hook.**
It found personal data or a secret. Move it into a `.local` file. If it's a false positive, add
`personal-check: allow` to that line.
