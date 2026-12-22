#!/usr/bin/env bash
# Volume keys: volume.sh up|down|mute|mic-mute
# Quickshell notices the change and shows the popup; swayosd does while it runs instead.
sink=@DEFAULT_AUDIO_SINK@ source=@DEFAULT_AUDIO_SOURCE@
case "$1" in
    up)       wpctl set-mute "$sink" 0; wpctl set-volume -l 1 "$sink" 5%+ ;;
    down)     wpctl set-volume "$sink" 5%- ;;
    mute)     wpctl set-mute "$sink" toggle ;;
    mic-mute) wpctl set-mute "$source" toggle; sink=$source ;;
    *) echo "usage: volume.sh up|down|mute|mic-mute" >&2; exit 1 ;;
esac

pgrep -x swayosd-server >/dev/null || exit 0
read -r _ level muted < <(wpctl get-volume "$sink")
icon=audio-volume-high-symbolic
[ "$1" = mic-mute ] && icon=audio-input-microphone-symbolic
swayosd-client --custom-icon "$icon" --custom-progress "$level" --custom-progress-text "${muted:-$(awk "BEGIN {printf \"%d%%\", $level * 100 + .5}")}"
