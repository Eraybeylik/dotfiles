#!/usr/bin/env bash
# Render the fixed palette (matugen/palette.json) into every app's config.
# Run after editing the palette or a template; wallpapers never touch colors.
set -euo pipefail

matugen json "$HOME/.config/matugen/palette.json"

# Toggle so running GTK apps reload gtk.css
gsettings set org.gnome.desktop.interface gtk-theme ""
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
gsettings set org.gnome.desktop.interface color-scheme prefer-dark

"$HOME/.config/hypr/scripts/sddm-sync.sh"
