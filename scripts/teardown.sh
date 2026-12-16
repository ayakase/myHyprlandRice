#!/usr/bin/env bash
# Stop the nested test session and only processes launched from static-rice.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$REPO/home/.config"
DATA="$REPO/home/.local/share/static-rice"
STATE="${STATIC_RICE_STATE:-${XDG_STATE_HOME:-$HOME/.local/state}/static-rice-test}"
export STATIC_RICE_STATE="$STATE"

if [ -f "$STATE/run/nested.pid" ]; then
  pid=$(cat "$STATE/run/nested.pid" 2>/dev/null || true)
  if [ -n "${pid:-}" ] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid" 2>/dev/null || true
    sleep 0.5
    kill -9 "$pid" 2>/dev/null || true
  fi
  : >"$STATE/run/nested.pid"
fi

pkill -f "^Hyprland -c $CONF/hypr/hyprland.lua" 2>/dev/null || true
pkill -f "^waybar -c $CONF/waybar/config.jsonc" 2>/dev/null || true
pkill -f "^dunst -conf $CONF/dunst/dunstrc" 2>/dev/null || true
pkill -f "^hypridle -c $CONF/hypr/hypridle.conf" 2>/dev/null || true
pkill -f "^hyprlock -c $CONF/hypr/hyprlock.conf" 2>/dev/null || true
pkill -f "$DATA/bin/cava.py" 2>/dev/null || true
pkill -f "wlogout.*$CONF/wlogout" 2>/dev/null || true
pkill -f "rofi.*$CONF/rofi" 2>/dev/null || true

bash "$DATA/bin/session-stop.sh" >/dev/null 2>&1 || true
echo "static-rice test session stopped. The live session was not touched."
