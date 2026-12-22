#!/usr/bin/env bash
# Caffeine: hold a systemd idle inhibitor so the screen stays awake. hypridle
# honours it but keeps running, so locking (manual or before hibernate) still
# works. Toggled from the bar or SUPER+CTRL+I.

UNIT=caffeine.service

active() { systemctl --user is-active --quiet "$UNIT"; }

notify() {
    notify-send -e -h string:x-canonical-private-synchronous:caffeine "Caffeine" "$1"
}

case "$1" in
    toggle)
        if active; then
            systemctl --user stop "$UNIT"
            notify "Off - normal idle behavior"
        elif systemd-run --user --quiet --collect --unit="$UNIT" \
            systemd-inhibit --what=idle --who=caffeine --why="Caffeine is on" sleep infinity; then
            notify "On - screen stays awake"
        else
            notify "Could not start the idle inhibitor"
        fi
        pkill -SIGRTMIN+9 waybar
        qs ipc call status refresh >/dev/null 2>&1
        ;;
    status)
        if active; then
            printf '{"text":"󰅶","tooltip":"Caffeine on - screen stays awake","class":"active"}\n'
        else
            printf '{"text":"󰒲","tooltip":"Idle: normal - click to keep screen awake","class":"inactive"}\n'
        fi
        ;;
    *)
        echo "usage: caffeine.sh toggle|status" >&2
        exit 1
        ;;
esac
