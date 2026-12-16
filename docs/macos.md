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

## Without the tiling desktop

You can keep only the terminal side. Don't install AeroSpace (comment it out in `packages/Brewfile`), answer **n**
to the macOS defaults and services, and remove `home/.config/aerospace` from your fork.
