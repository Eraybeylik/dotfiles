#!/usr/bin/env bash
# Web search (SUPER+I): pick a site, or type anything else to search Google.
# If the text also matches a site, Ctrl+Enter searches for it instead.

declare -A SITES=(
    [Google]="https://www.google.com/"
    [Gmail]="https://mail.google.com/"
    [YouTube]="https://www.youtube.com/"
    [GitHub]="https://www.github.com/"
    [Reddit]="https://www.reddit.com/"
    [Twitter]="https://www.twitter.com/"
)

choice=$(printf '%s\n' Google Gmail YouTube GitHub Reddit Twitter |
    rofi -dmenu -i -p "Web" -theme "$HOME/.config/rofi/applets/menu.rasi" \
        -theme-str 'entry { placeholder: "Search the web or pick a site"; }')

[[ -n "$choice" ]] || exit 0

url="${SITES[$choice]:-https://www.google.com/search?q=$(jq -rn --arg q "$choice" '$q | @uri')}"

# New window: a tab in an existing Chrome could open unseen on another workspace
exec google-chrome-stable --new-window "$url" --enable-features=UseOzonePlatform --ozone-platform=wayland
