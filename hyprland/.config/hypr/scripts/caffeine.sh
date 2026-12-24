#!/usr/bin/env bash
# Caffeine: hold a systemd idle inhibitor so the screen stays awake. hypridle
# honours it but keeps running, so locking (manual or before hibernate) still
# works. Toggled from the bar or SUPER+CTRL+I; `on 60` turns itself off after
# 60 minutes.

UNIT=caffeine.service

active() { systemctl --user is-active --quiet "$UNIT"; }

notify() {
    notify-send -e -h string:x-canonical-private-synchronous:caffeine "Caffeine" "$1"
}

# start [minutes]
start() {
    local length=infinity name="Caffeine" note="On - screen stays awake" until
    if [[ -n "$1" ]]; then
        until=$(date -d "+$1 minutes" +%H:%M)
        length=$1 name="Caffeine until $until" note="On until $until"
    fi
    active && systemctl --user stop "$UNIT"
    if systemd-run --user --quiet --collect --unit="$UNIT" --description="$name" \
        --property=ExecStopPost="-qs ipc call status refresh" \
        systemd-inhibit --what=idle --who=caffeine --why="Caffeine is on" "$(realpath "$0")" wait "$length"; then
        notify "$note"
    else
        notify "Could not start the idle inhibitor"
    fi
}

case "$1" in
    toggle)
        if active; then
            systemctl --user stop "$UNIT"
            notify "Off - normal idle behavior"
        else
            start
        fi
        qs ipc call status refresh >/dev/null 2>&1
        ;;
    on)
        if [[ -n "$2" && ! "$2" =~ ^[1-9][0-9]*$ ]]; then
            echo "usage: caffeine.sh on [minutes]" >&2
            exit 1
        fi
        start "$2"
        qs ipc call status refresh >/dev/null 2>&1
        ;;
    wait) # runs inside the unit
        [[ "$2" == infinity ]] && exec sleep infinity
        sleep "${2}m"
        notify "Off - time is up"
        ;;
    status)
        if active; then
            since=$(systemctl --user show "$UNIT" -P ActiveEnterTimestamp --timestamp=unix)
            format=%H:%M
            [[ $(date -d "$since" +%F) == $(date +%F) ]] || format="%a %H:%M"
            detail="since $(LC_ALL=C date -d "$since" "+$format")"
            name=$(systemctl --user show "$UNIT" -P Description)
            [[ "$name" == "Caffeine until "* ]] && detail=${name#Caffeine }
            printf '{"class":"active","detail":"%s"}\n' "$detail"
        else
            printf '{"class":"inactive","detail":""}\n'
        fi
        ;;
    *)
        echo "usage: caffeine.sh toggle|on [minutes]|status" >&2
        exit 1
        ;;
esac
