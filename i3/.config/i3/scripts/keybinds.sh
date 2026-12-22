#!/usr/bin/env bash
# Searchable keybind list (SUPER+K). Reads the "##" comment above each bind in the i3 config.
awk '
    /^## / { text = substr($0, 4); next }
    /^bindsym/ && text { key = $2; gsub(/\$mod/, "Super", key); gsub(/\+/, " + ", key); printf "%-28s %s\n", key, text }
    { text = "" }
' "$HOME/.config/i3/config" |
    rofi -dmenu -i -theme "$HOME/.config/rofi/applets/menu.rasi" \
        -theme-str 'window { width: 52em; background-color: @surface; border-radius: 0px; } listview { lines: 16; }' >/dev/null
