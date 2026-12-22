#!/usr/bin/env bash
# Volume keys: volume.sh up|down|mute|mic-mute
# Quickshell notices the change and shows the popup.
sink=@DEFAULT_AUDIO_SINK@ source=@DEFAULT_AUDIO_SOURCE@
case "$1" in
    up)       wpctl set-mute "$sink" 0; wpctl set-volume -l 1 "$sink" 5%+ ;;
    down)     wpctl set-volume "$sink" 5%- ;;
    mute)     wpctl set-mute "$sink" toggle ;;
    mic-mute) wpctl set-mute "$source" toggle ;;
    *) echo "usage: volume.sh up|down|mute|mic-mute" >&2; exit 1 ;;
esac
