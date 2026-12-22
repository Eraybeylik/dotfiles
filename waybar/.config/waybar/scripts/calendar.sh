#!/usr/bin/env bash
# Waybar clock click: toggle Google Calendar as a floating Chrome app window
# (float/size rule: calendar-popup in hyprland.lua).

addr=$(hyprctl clients -j | jq -r '[.[] | select(.class | test("^chrome-calendar\\.google\\.com"))][0].address // empty')

if [[ -n "$addr" ]]; then
    hyprctl dispatch "hl.dsp.window.close({ window = \"address:$addr\" })"
else
    exec google-chrome-stable --app=https://calendar.google.com/calendar/r --enable-features=UseOzonePlatform --ozone-platform=wayland
fi
