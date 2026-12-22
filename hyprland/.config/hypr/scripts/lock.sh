#!/usr/bin/env bash
# Lock the session with the Quickshell lock screen. If it cannot start or dies,
# the session stays locked and hyprlock takes its place.

exec 9>"$XDG_RUNTIME_DIR/lock-screen.lock"
flock -n 9 || exit 0 # locked already
pidof -q hyprlock && exit 0

# No crash handler: it would restart the lock on its own, next to hyprlock.
# Without fd 9: nothing left behind may look like a locked screen.
QS_DISABLE_CRASH_HANDLER=1 qs -p ~/.config/quickshell/lock.qml 9>&- || hyprlock 9>&-
