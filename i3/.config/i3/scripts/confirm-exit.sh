#!/usr/bin/env bash
# Ask before ending the i3 session (SUPER+M)
choice=$(printf '%s\n' "󰌍  Cancel" "󰍃  Log out" |
    rofi -dmenu -i -theme "$HOME/.config/rofi/applets/menu.rasi" \
        -theme-str 'window { background-color: @surface; border-radius: 0px; } entry { placeholder: "End the session?"; }')
[[ "$choice" == *"Log out" ]] && i3-msg exit
