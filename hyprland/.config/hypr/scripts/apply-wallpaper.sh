#!/usr/bin/env bash
set -uo pipefail

# Get wallpaper path from argument or waypaper config
if [[ $# -ge 1 && -f "$1" ]]; then
    WALLPAPER="$1"
else
    WALLPAPER=$(python3 -c "
import configparser, os
c = configparser.RawConfigParser()
c.read(os.path.expanduser('~/.config/waypaper/config.ini'))
print(os.path.expanduser(c.get('Settings', 'wallpaper', fallback='')))
")
fi

[[ -f "$WALLPAPER" ]] || { echo "File not found: $WALLPAPER" >&2; exit 1; }

# Remember it (restore-wallpaper.sh), then update the lock and login screens
printf '%s\n' "$WALLPAPER" > "$HOME/.cache/last_wallpaper"
ln -sfn "$WALLPAPER" "$HOME/.local/share/bg"
~/.config/hypr/scripts/sddm-sync.sh
notify-send -e -h string:x-canonical-private-synchronous:wallpaper "Wallpaper" "$(basename "$WALLPAPER")" -i "$WALLPAPER"
