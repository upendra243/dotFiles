# tmux demo: splits and Ctrl-hjkl navigation.  Render: vhs docs/demos/tmux.tape
Output docs/assets/tmux.gif
Set Shell zsh
Set FontFamily "JetBrainsMono Nerd Font"
Set FontSize 15
Set Width 1280
Set Height 720
Set Theme "TokyoNight"

Hide
Type "tmux -L demo new -s demo" Enter
Sleep 1s
Show
Ctrl+A
Type "|"
Sleep 800ms
Type "btop" Enter
Sleep 1.5s
Ctrl+H
Sleep 500ms
Ctrl+A
Type "-"
Sleep 800ms
Type "ll" Enter
Sleep 1.5s
Ctrl+K
Sleep 1s
Ctrl+A
Type "z"
Sleep 1.5s
Ctrl+A
Type "z"
Sleep 1s
Hide
Type "tmux -L demo kill-server" Enter
