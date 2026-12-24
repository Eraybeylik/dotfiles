#!/usr/bin/env bash
# Performance mode: no animations, blur, shadows, gaps or round corners, for
# games and virtual machines. Turning it off puts back the values from before;
# a Hyprland reload does too.

notify() {
    notify-send -e -h string:x-canonical-private-synchronous:performance "Performance mode" "$1"
}

active() { hyprctl getoption animations:enabled -j | jq -e '.bool == false' >/dev/null; }

case "$1" in
    toggle)
        if active; then
            hyprctl eval 'if before_performance then hl.config(before_performance) before_performance = nil end' >/dev/null
            active && hyprctl reload >/dev/null
            notify "Off"
        else
            hyprctl eval '
                local get = hl.get_config
                before_performance = {
                    general = { gaps_in = get("general.gaps_in"), gaps_out = get("general.gaps_out") },
                    decoration = {
                        rounding = get("decoration.rounding"),
                        blur = { enabled = get("decoration.blur.enabled") },
                        shadow = { enabled = get("decoration.shadow.enabled") },
                    },
                    animations = { enabled = true },
                }
                hl.config({
                    general = { gaps_in = 0, gaps_out = 0 },
                    decoration = { rounding = 0, blur = { enabled = false }, shadow = { enabled = false } },
                    animations = { enabled = false },
                })' >/dev/null
            notify "On - no animations, blur or gaps"
        fi
        qs ipc call status refresh >/dev/null 2>&1
        ;;
    status)
        if active; then
            printf '{"class":"active"}\n'
        else
            printf '{"class":"inactive"}\n'
        fi
        ;;
    *)
        echo "usage: performance.sh toggle|status" >&2
        exit 1
        ;;
esac
