#!/usr/bin/env bash
# Window switcher (SUPER+TAB): the launcher theme, listing open windows
pkill -x rofi
rofi -show window -modi window -show-icons -window-format "{c} · {t}" \
    -theme ~/.config/rofi/launchers/launcher.rasi
