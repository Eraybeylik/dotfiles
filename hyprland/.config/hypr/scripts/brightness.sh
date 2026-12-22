#!/usr/bin/env bash
# Laptop backlight + external monitors (DDC/CI via ddcutil), kept in sync.
# Usage: brightness.sh up|down|set PERCENT
# Laptop panel is the source of truth; externals follow its percentage after a
# short debounce, because ddcutil is slow (~0.5s per write) and scrolls burst.

STEP=5
MIN=5  # raw floor, so both screens never go fully dark
STATE="${XDG_RUNTIME_DIR:-/tmp}/brightness"
mkdir -p "$STATE"

laptop_pct() {
  brightnessctl -m | awk -F, '{gsub("%", "", $4); print $4}'
}

sync_externals() {
  command -v ddcutil >/dev/null || return
  local pid_file="$STATE/sync.pid"
  [[ -f "$pid_file" ]] && kill "$(cat "$pid_file")" 2>/dev/null
  (
    sleep 0.4
    pct="$(laptop_pct)"
    # Detect buses once; DDC detection is the slowest part
    [[ -s "$STATE/buses" ]] || ddcutil detect --brief 2>/dev/null |
      awk '/^Display/ {ok=1} /^Invalid/ {ok=0} ok && /I2C bus:/ {sub(".*i2c-", ""); print}' >"$STATE/buses"
    while read -r bus; do
      ddcutil --bus "$bus" --noverify setvcp 10 "$pct" 2>/dev/null
    done <"$STATE/buses"
    rm -f "$pid_file"
  ) &
  echo $! >"$pid_file"
}

show_osd() {
  qs ipc call osd brightness "$(laptop_pct)" >/dev/null 2>&1
}

case "$1" in
  up)   brightnessctl -q set "${STEP}%+"; show_osd; sync_externals ;;
  down) brightnessctl -q -n"$MIN" set "${STEP}%-"; show_osd; sync_externals ;;
  set)  brightnessctl -q -n"$MIN" set "$2%"; sync_externals ;;
  *) echo "usage: brightness.sh up|down|set PERCENT" >&2; exit 1 ;;
esac
