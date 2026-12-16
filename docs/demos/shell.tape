# Shell demo: prompt, vi mode, fzf history, zoxide, eza.  Render: vhs docs/demos/shell.tape
Output docs/assets/shell.gif
Set Shell zsh
Set FontFamily "JetBrainsMono Nerd Font"
Set FontSize 16
Set Width 1200
Set Height 640
Set Padding 20
Set Theme "TokyoNight"
Set TypingSpeed 60ms

Hide
Type "cd ~ && clear" Enter
Show
Sleep 800ms
Type "lt ~/.dotfiles/home/.config --level=1" Enter
Sleep 2s
Type "z dotfiles" Enter
Sleep 1s
Type "git lg -5" Enter
Sleep 2.5s
Ctrl+R
Sleep 600ms
Type "install"
Sleep 1.5s
Escape
Sleep 500ms
Type "echo vi mode: jj to normal, then b to jump back"
Sleep 300ms
Type "jj"
Sleep 300ms
Type "bbb"
Sleep 2s
