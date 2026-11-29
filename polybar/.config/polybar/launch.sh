#!/usr/bin/env bash
# (Re)start polybar. Called from i3 with exec_always.
pkill -x polybar 2>/dev/null
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done
polybar main >/tmp/polybar.log 2>&1 &
