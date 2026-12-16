#!/usr/bin/env bash
# App name -> sketchybar-app-font ligature. Unknown apps get a generic icon.
icon_for() {
  case "$1" in
    Ghostty | Terminal | iTerm2 | WezTerm | kitty | Alacritty) echo ":terminal:" ;;
    "Google Chrome") echo ":google_chrome:" ;;
    Safari) echo ":safari:" ;;
    Firefox) echo ":firefox:" ;;
    Arc) echo ":arc:" ;;
    Code | "Visual Studio Code" | Cursor) echo ":code:" ;;
    Xcode) echo ":xcode:" ;;
    "Android Studio") echo ":android_studio:" ;;
    Slack) echo ":slack:" ;;
    "Microsoft Teams") echo ":microsoft_teams:" ;;
    Mail) echo ":mail:" ;;
    "Microsoft Outlook") echo ":microsoft_outlook:" ;;
    Finder) echo ":finder:" ;;
    Spotify) echo ":spotify:" ;;
    Notes) echo ":notes:" ;;
    Calendar) echo ":calendar:" ;;
    "System Settings") echo ":gear:" ;;
    *) echo ":default:" ;;
  esac
}
