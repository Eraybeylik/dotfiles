#!/usr/bin/env bash
# screenshot.sh area|window|screen: saves to ~/Pictures/Screenshots and copies to the clipboard
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
file="$dir/$(date +%F_%H-%M-%S).png"

case "$1" in
    # Flameshot: select, draw arrows/boxes/blur, Enter copies and saves
    area) exec flameshot gui --clipboard --path "$file" ;;
    window) import -window "$(xdotool getactivewindow)" "$file" ;;
    screen) import -window root "$file" ;;
    *) echo "usage: ${0##*/} area|window|screen" >&2; exit 1 ;;
esac

xclip -selection clipboard -t image/png -i "$file"
notify-send -i "$file" "Screenshot copied" "${file##*/}"
