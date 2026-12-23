#!/usr/bin/env bash
# Install the login theme. Run as: sudo system/sddm/setup-sddm-theme.sh
# Run it again after changing anything in system/sddm/theme/.
#
# The greeter runs as the `sddm` user and cannot read $HOME, so the colours and
# the wallpaper are synced to a user-owned dir in /var/lib and the theme reaches
# them through two symlinks. Only data (an INI file and a JPEG) lives there. The
# QML is a root-owned copy, so the user cannot inject code into the greeter.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Run with sudo" >&2; exit 1; }
owner="${SUDO_USER:?Run via sudo from your user account}"

theme=/usr/share/sddm/themes/terminal
data=/var/lib/sddm-theme
here="$(cd "$(dirname "$0")" && pwd)"

install -d -m 755 -o "$owner" -g "$owner" "$data"
install -d -m 755 "$theme"
install -m 644 -o root -g root "$here"/theme/* "$theme/"
ln -sfn "$data/theme.conf" "$theme/theme.conf"
ln -sfn "$data/wallpaper.jpg" "$theme/wallpaper.jpg"

# Colours and wallpaper first, the switch to the theme last
sudo -u "$owner" -H "$here/../../hyprland/.config/hypr/scripts/sddm-sync.sh"
[ -s "$data/theme.conf" ] || { echo "No colours yet: run apply-theme.sh, then this script again" >&2; exit 1; }
install -D -m 644 -o root -g root "$here/10-theme.conf" /etc/sddm.conf.d/10-theme.conf
rm -f /etc/sddm.conf.d/10-silent-theme.conf # the theme used before this one

echo "Done. The new login screen shows after the next logout or reboot."
