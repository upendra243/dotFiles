# macOS setup notes

## First run checklist

1. `./install.sh`: answer **y** to the macOS defaults and to starting the desktop services.
2. **Accessibility:** open System Settings → Privacy & Security → Accessibility and enable **AeroSpace**.
   It can't move windows without this.
3. **Karabiner** (if you opted in): open Karabiner-Elements once and approve the driver and input monitoring
   prompts. The Caps Lock rule is already configured.
4. **Raycast:** open it, and in Settings → General set the hotkey to `alt d` (i3 muscle memory) or keep `cmd space`.
5. **Log out and back in.** The hidden menu bar, single Space across displays and key repeat changes need a fresh
   login.

## What `macos/defaults.sh` changes

Every value is written to your own user preferences, and the previous value is saved first.

| Setting | Why |
|---|---|
| Dock auto-hides instantly, no recent apps | Out of the way |
| Menu bar auto-hides | SketchyBar replaces it |
| "Displays have separate Spaces" off | Recommended by AeroSpace for multiple monitors |
| Don't rearrange Spaces; group windows by app in Mission Control | Recommended by AeroSpace |
| Window animations off, faster resize | Snappier |
| Fast key repeat; press-and-hold repeats instead of showing accents | Holding `j` in Vim scrolls |
| Ctrl+Cmd drag moves any window | Handy for floating windows |
| Stage Manager off; clicking the wallpaper doesn't show the desktop | No surprises |
| Finder: path bar, list view, all extensions, full path in the title | |

Run it again any time with `macos/defaults.sh`. `install.sh --restore` runs the generated restore script, which
puts every old value back.

## Services

SketchyBar and JankyBorders run as Homebrew services (LaunchAgents in `~/Library/LaunchAgents`). AeroSpace starts
itself at login (`start-at-login = true`).

```bash
brew services restart sketchybar   # after editing the bar
sketchybar --reload
aerospace reload-config            # or alt-shift-c
brew services list
```

## Wallpaper

For the clean look, use System Settings → Wallpaper → Colors → Custom with `#1a1b26` (Tokyo Night background),
or any dark image.

## Turning the tiling desktop off

Not getting along with tiling yet? You can switch off just the desktop part by hand and keep the terminal setup
(zsh, Neovim, tmux, Ghostty, git). Each level includes the ones before it, and nothing here needs the installer.

`./install.sh --restore` is the other option, but it undoes **everything**, terminal included. It puts back your
old macOS settings and stops SketchyBar and borders, but it leaves AeroSpace running and its login item in place,
and it doesn't uninstall anything.

### Level 1: take a break (undo by reversing the steps)

1. **AeroSpace:** click its menu bar icon → **Disable** (windows float normally), or **Quit AeroSpace**.
2. **Bar and borders:**
   ```bash
   brew services stop sketchybar
   brew services stop borders
   ```
   `stop` also keeps them from starting at the next login.
3. **Dock:** System Settings → Desktop & Dock → turn off **Automatically hide and show the Dock**.
4. **Menu bar:** System Settings → Control Center → **Automatically hide and show the menu bar** → **Never**.

Back to tiling: open AeroSpace, `brew services start sketchybar` and `brew services start borders`, then hide the
Dock and menu bar again.

### Level 2: keep it off after restarts

1. **AeroSpace login item:** System Settings → General → Login Items & Extensions → remove **AeroSpace**. Don't
   open AeroSpace again, since `start-at-login = true` in its config adds the item back.
2. **Mission Control:** System Settings → Desktop & Dock → Mission Control: set **Automatically rearrange Spaces
   based on most recent use**, **Group windows by application** and **Displays have separate Spaces** the way you
   had them (macOS turns all three on by default; the Spaces change needs a logout). In the same pane, set
   **Click wallpaper to reveal desktop** back to **Always** if you used it, and Stage Manager if you used it.
3. **Keyboard:** System Settings → Keyboard → set **Key repeat rate** and **Delay until repeat** to taste. To get
   the accent popup back when holding a key:
   ```bash
   defaults delete -g ApplePressAndHoldEnabled
   ```
4. **Window animations** (optional, these have no switch in System Settings):
   ```bash
   defaults delete -g NSAutomaticWindowAnimationsEnabled
   defaults delete -g NSWindowResizeTime
   ```
5. **Karabiner** (if you opted in): quit Karabiner-Elements from its menu bar icon, or remove the Caps Lock rule in
   Settings → Complex Modifications.

Shortcut for the settings in steps 2 to 4: the installer saved your exact previous values in
`~/.dotfiles-backup/<timestamp>/macos-defaults-restore.sh`. Read it, then run it with `bash` to put back only those
settings (Finder's included). It doesn't touch any links.

### Level 3: remove the apps

```bash
brew uninstall --cask aerospace
brew uninstall sketchybar borders
```

Karabiner-Elements needs its own uninstaller: Karabiner-Elements Settings → Misc → **Uninstall**. The configs in
`~/.config/aerospace`, `sketchybar` and `borders` are only symlinks into the repo and do nothing without the apps.

Back to tiling: run `./install.sh` again.

## Without the tiling desktop

To install only the terminal side in the first place: don't install AeroSpace (comment it out in
`packages/Brewfile`), answer **n** to the macOS defaults and services, and remove `home/.config/aerospace` from your
fork.
