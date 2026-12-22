#!/usr/bin/env bash
# Ask before ending the Hyprland session (SUPER+M)
choice=$(printf '%s\n' "󰌍  Cancel" "󰍃  Log out" |
    rofi -dmenu -i -theme "$HOME/.config/rofi/applets/menu.rasi" -theme-str 'entry { placeholder: "End the session?"; }')
[[ "$choice" == *"Log out" ]] && hyprctl dispatch 'hl.dsp.exit()'
