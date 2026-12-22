#!/usr/bin/env bash
# Wallpaper list for the Quickshell picker: "name<TAB>color group" per line.
# Renders missing previews (1066x600) and their color group into the cache first.

wall_dir="$HOME/Pictures/Wallpapers"
export cache_dir="$HOME/.cache/wallpreview"
mkdir -p "$cache_dir"

# Color group: the hue carrying the most saturated pixels, gray when few are saturated
prepare() {
    local out="$cache_dir/$1"
    magick "$wall_dir/$1[0]" -thumbnail 1066x600^ -gravity center -extent 1066x600 -quality 88 "jpg:$out.tmp" || return
    magick "$out.tmp" -resize '32x32!' -colorspace HSB -depth 8 -format '%c' txt:- | awk -F'[(,)]' '
        /^#/ {next}
        { h = $3 / 255 * 360; s = $4 / 255; b = $5 / 255; w = s * b; n++
          if (s < .25 || b < .15) next
          sum += w
          g = h < 15 || h >= 345 ? "red" : h < 42 ? "orange" : h < 68 ? "yellow" : h < 165 ? "green" : h < 255 ? "blue" : h < 290 ? "purple" : "pink"
          a[g] += w }
        END { best = "gray"; if (sum / n > .06) for (g in a) if (a[g] > top) { top = a[g]; best = g }; print best }' > "$out.color"
    mv "$out.tmp" "$out.jpg"
}
export wall_dir
export -f prepare

mapfile -t names < <(find -L "$wall_dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \) -printf '%f\n' | LC_ALL=C sort -V)

for name in "${names[@]}"; do
    [[ "$cache_dir/$name.jpg" -nt "$wall_dir/$name" ]] || printf '%s\0' "$name"
done | xargs -0 -r -P 4 -I{} nice bash -c 'prepare "$1"' _ {}

for name in "${names[@]}"; do
    [[ -f "$cache_dir/$name.jpg" ]] || continue # unreadable image
    read -r color < "$cache_dir/$name.color"
    printf '%s\t%s\n' "$name" "$color"
done
