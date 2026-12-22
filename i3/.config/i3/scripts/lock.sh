#!/usr/bin/env bash
# Lock screen (SUPER+L), i3lock-color with the shared palette
exec i3lock -c 111318 --clock --indicator --radius 110 --ring-width 6 \
    --time-font="GeistMono Nerd Font" --date-font="GeistMono Nerd Font" \
    --time-str="%H:%M" --date-str="%a %d %b" --time-size=40 --date-size=16 \
    --time-color=e6e8eeff --date-color=868e9dff \
    --inside-color=1a1d24ff --ring-color=2f3541ff --line-uses-inside \
    --keyhl-color=4d9fffff --bshl-color=ef596fff --separator-color=00000000 \
    --insidever-color=1a1d24ff --ringver-color=4d9fffff --verif-color=e6e8eeff \
    --insidewrong-color=1a1d24ff --ringwrong-color=ef596fff --wrong-color=ef596fff
