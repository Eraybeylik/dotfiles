#!/usr/bin/env bash
# Wallpaper picker: rofi grid with cached 16:9 thumbnails (SUPER+SHIFT+W).
# Based on WallSelect, Copyright (C) 2021-2025 gh0stzk <z0mbi3.zk@protonmail.com>
# Licensed under GPL-3.0 license

wall_dir="$HOME/Pictures/Wallpapers"
export cache_dir="$HOME/.cache/wallthumbs"
mkdir -p "$cache_dir"

find_walls() {
    find -L "$wall_dir" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \) "$@"
}

# Render missing or outdated thumbnails ([0] = first frame of a gif)
make_thumb() {
    local thumb="$cache_dir/$(basename "$1").jpg"
    [[ "$thumb" -nt "$1" ]] || magick "$1[0]" -thumbnail 480x270^ -gravity center -extent 480x270 -quality 85 "$thumb"
}
export -f make_thumb
find_walls -print0 | xargs -0 -r -P 4 -I{} bash -c 'make_thumb "$1"' _ {}

# Drop thumbnails whose wallpaper is gone
for thumb in "$cache_dir"/*.jpg; do
    [[ -f "$wall_dir/$(basename "$thumb" .jpg)" ]] || rm -f "$thumb"
done

pkill -x rofi
choice=$(find_walls -printf '%f\n' | LC_ALL=C sort -V |
    while IFS= read -r name; do
        printf '%s\0icon\x1f%s\n' "$name" "$cache_dir/$name.jpg"
    done | rofi -dmenu -i -theme "$HOME/.config/rofi/applets/wallSelect.rasi")

[[ -n "$choice" && -f "$wall_dir/$choice" ]] || exit 0

awww img "$wall_dir/$choice" --transition-fps 60 --transition-type grow --transition-duration 1.5
exec "$HOME/.config/hypr/scripts/apply-wallpaper.sh" "$wall_dir/$choice"
