#!/usr/bin/env bash
# Run the static rice as a nested Hyprland session on top of the live one.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$REPO/home/.config"
DATA="$REPO/home/.local/share/static-rice"
CONF_FILE="$CONF/hypr/hyprland.lua"
export STATIC_RICE_CONFIG="$CONF"
export STATIC_RICE_DATA="$DATA"

TEST_W="${STATIC_RICE_TEST_W:-1280}"
TEST_H="${STATIC_RICE_TEST_H:-800}"
TEST_SCALE="${STATIC_RICE_TEST_SCALE:-1}"
STATE="${STATIC_RICE_STATE:-${XDG_STATE_HOME:-$HOME/.local/state}/static-rice-test}"
export STATIC_RICE_STATE="$STATE"

if [ -z "${WAYLAND_DISPLAY:-}" ]; then
  echo "Launch this from inside your running Hyprland session." >&2
  exit 1
fi
if [ ! -f "$CONF_FILE" ]; then
  echo "Static config not found: $CONF_FILE" >&2
  exit 1
fi
if command -v pgrep >/dev/null && pgrep -f "^Hyprland -c $CONF_FILE" >/dev/null 2>&1; then
  echo "A static-rice test session is already running." >&2
  echo "Stop it with: bash $REPO/scripts/teardown.sh" >&2
  exit 1
fi

mkdir -p "$STATE/run"
cat <<EOF
==============================================================================
 STATIC RICE — nested test session
 Exit the nested session with:  SUPER + DELETE
 Emergency stop from outside:   bash $REPO/scripts/teardown.sh
 Test keys: click preview then SUPER+SHIFT+F12, use unmodified keys.
 The live HyDE session and all of ~/.config are NOT modified.
==============================================================================
EOF

dbus-run-session -- env \
  STATIC_RICE_TEST=1 \
  STATIC_RICE_TEST_SCALE="$TEST_SCALE" \
  STATIC_RICE_CONFIG="$CONF" \
  STATIC_RICE_DATA="$DATA" \
  STATIC_RICE_STATE="$STATE" \
  HYPRLAND_CONFIG="$CONF_FILE" \
  Hyprland -c "$CONF_FILE" &
NESTED_PID=$!
printf '%s\n' "$NESTED_PID" >"$STATE/run/nested.pid"

# Shrink the nested compositor's host window.
nested_hypr_pid=""
for _ in $(seq 1 40); do
  nested_hypr_pid=$(pgrep -f "^Hyprland -c $CONF_FILE" | head -n1 || true)
  [ -n "$nested_hypr_pid" ] && break
  sleep 0.25
done

if [ -n "${nested_hypr_pid:-}" ] && command -v jq >/dev/null 2>&1; then
  addr=""
  for _ in $(seq 1 20); do
    addr=$(hyprctl clients -j 2>/dev/null |
      jq -r --argjson p "$nested_hypr_pid" \
        '.[] | select(.pid == $p) | .address' |
      head -n1 || true)
    [ -n "$addr" ] && break
    sleep 0.25
  done
  if [ -n "${addr:-}" ]; then
    # This Hyprland build parses `hyprctl dispatch` as Lua, so use eval with
    # hl.dsp. Retry: the host may map the window before its surface settles.
    for _ in $(seq 1 10); do
      hyprctl eval "local w=hl.get_window(\"address:$addr\"); if w then if not w.floating then hl.dispatch(hl.dsp.window.float({action='toggle',window=w})) end; hl.dispatch(hl.dsp.window.resize({window=w,x=$TEST_W,y=$TEST_H,exact=true})); hl.dispatch(hl.dsp.window.center({window=w})) end" >/dev/null 2>&1 || true
      sleep 0.4
      size=$(hyprctl clients -j 2>/dev/null |
        jq -r --arg a "$addr" '.[] | select(.address == $a) | "\(.size[0])x\(.size[1])"' |
        head -n1 || true)
      [ "$size" = "${TEST_W}x${TEST_H}" ] && break
    done
    echo "Preview window resized to ${TEST_W}x${TEST_H} at scale ${TEST_SCALE} (actual: ${size:-unknown})."

    nested_socket=$(hyprctl instances -j 2>/dev/null |
      jq -r --argjson p "$nested_hypr_pid" '.[] | select(.pid == $p) | .wl_socket' |
      head -n1 || true)
    if [ -n "${nested_socket:-}" ]; then
      env WAYLAND_DISPLAY="$nested_socket" \
        XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}" \
        awww img "$DATA/assets/wallpaper.jpg" --resize crop >/dev/null 2>&1 || true
    fi
  fi
fi

cleanup() {
  bash "$DATA/bin/session-stop.sh" >/dev/null 2>&1 || true
}
trap cleanup EXIT
wait "$NESTED_PID"
