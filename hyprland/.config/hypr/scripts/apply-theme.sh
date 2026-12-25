#!/usr/bin/env bash
# Render a theme of matugen/themes.json into every app's config.
#   apply-theme.sh [theme]    without a name: the current theme again, after
#                             editing it or a template
# Wallpapers never touch colors.
set -euo pipefail

dir="$HOME/.config/matugen"
theme=${1:-$(jq -r .theme "$dir/palette.json")}

# One at a time when themes are picked quickly one after another
exec 9> "${XDG_RUNTIME_DIR:-/tmp}/apply-theme.lock"
flock 9

# palette.json is what matugen and Quickshell read: roles that are the same
# color are filled in, and every color is written for all three schemes
new=$(jq -ce --arg id "$theme" '
    .[] | select(.id == $id) | .ansi as $ansi | .colors
    | . + {
        primary_fixed: .primary, on_primary_fixed: .on_primary, on_primary_fixed_variant: .primary_container,
        secondary_fixed: .secondary, on_secondary_fixed: .on_secondary, on_secondary_fixed_variant: .secondary_container,
        tertiary_fixed: .tertiary, on_tertiary_fixed: .on_tertiary, on_tertiary_fixed_variant: .tertiary_container,
        background: .surface, on_background: .on_surface, surface_variant: .surface_container_highest,
        inverse_surface: .on_surface, inverse_on_surface: .surface_container,
        shadow: "#000000", scrim: "#000000", surface_tint: .primary, source_color: .primary
      }
    + ($ansi | with_entries(.key |= "ansi\(.)"))
    | map_values({ color: . } | { dark: ., default: ., light: . })
    | { theme: $id, is_dark_mode: true, mode: "dark", colors: . }
' "$dir/themes.json") || { echo "Unknown theme: $theme" >&2; exit 1; }
printf '%s\n' "$new" > "$dir/palette.json"

matugen json "$dir/palette.json"

# Toggle so running GTK apps reload gtk.css
gsettings set org.gnome.desktop.interface gtk-theme ""
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
gsettings set org.gnome.desktop.interface color-scheme prefer-dark

"$HOME/.config/hypr/scripts/sddm-sync.sh"
