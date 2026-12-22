#!/usr/bin/env bash
# Prints "<icon> <ip>" while a VPN tunnel (tun*, tap*, wg*) is up, nothing otherwise.
# `vpn.sh copy` puts the address on the clipboard (left click in the bar).
ip4=$(ip -4 -o addr show 2>/dev/null | awk '$2 ~ /^(tun|tap|wg)/ {sub("/.*", "", $4); print $4; exit}')
[ -n "$ip4" ] || exit 0

if [ "$1" = copy ]; then
    printf '%s' "$ip4" | xclip -selection clipboard
    notify-send -t 2000 "VPN IP copied" "$ip4"
else
    printf '󰖂 %s\n' "$ip4"
fi
