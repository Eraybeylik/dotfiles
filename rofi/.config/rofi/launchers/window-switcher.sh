#!/usr/bin/env bash
# Window switcher (SUPER+TAB): the launcher theme, listing open windows
# X11 has no blur here, so draw the menu solid with square corners
solid=()
[[ -n "$WAYLAND_DISPLAY" ]] || solid=(-theme-str 'window { background-color: @surface; border-radius: 0px; }')

pkill -x rofi
rofi -show window -modi window -show-icons -window-format "{c} · {t}" \
    -theme ~/.config/rofi/launchers/launcher.rasi "${solid[@]}"
