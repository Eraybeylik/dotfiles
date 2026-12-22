#!/usr/bin/env bash
# App launcher (SUPER+R)
# X11 has no blur here, so draw the menu solid with square corners
solid=()
[[ -n "$WAYLAND_DISPLAY" ]] || solid=(-theme-str 'window { background-color: @surface; border-radius: 0px; }')

pkill -x rofi
rofi -show drun -theme ~/.config/rofi/launchers/launcher.rasi "${solid[@]}"
