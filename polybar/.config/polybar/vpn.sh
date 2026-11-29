#!/usr/bin/env bash
# Prints "<icon> <ip>" while the tun0 tunnel is up, nothing otherwise.
ip4=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
[ -n "$ip4" ] && printf '󰖂 %s\n' "$ip4"
exit 0
