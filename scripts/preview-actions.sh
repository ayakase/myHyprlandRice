#!/usr/bin/env bash
# Control the nested preview from the live session without host keybinds.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$REPO/home/.config"
DATA="$REPO/home/.local/share/static-rice"

if [ -z "${WAYLAND_DISPLAY:-}" ]; then
  echo "Run this from the live Hyprland session." >&2
  exit 1
fi

inst=$(hyprctl instances -j 2>/dev/null || true)
SIG=$(printf '%s' "$inst" | jq -r --arg live "$WAYLAND_DISPLAY" '[.[] | select(.wl_socket != $live)] | sort_by(.time) | last | .instance // empty' 2>/dev/null)
WS=$(printf '%s' "$inst" | jq -r --arg live "$WAYLAND_DISPLAY" '[.[] | select(.wl_socket != $live)] | sort_by(.time) | last | .wl_socket // empty' 2>/dev/null)
PID=$(printf '%s' "$inst" | jq -r --arg live "$WAYLAND_DISPLAY" '[.[] | select(.wl_socket != $live)] | sort_by(.time) | last | .pid // empty' 2>/dev/null)

if [ -z "${SIG:-}" ]; then
  echo "No nested preview is running. Start it first:" >&2
  echo "  bash $REPO/scripts/test-parallel.sh" >&2
  exit 1
fi

run_in_preview() {
  hyprctl -i "$SIG" dispatch "hl.dsp.exec_cmd([[ $* ]])" >/dev/null 2>&1
}

case "${1:-status}" in
  status)
    echo "preview instance : $SIG"
    echo "preview socket   : $WS"
    echo "preview pid      : $PID"
    hyprctl -i "$SIG" monitors -j | jq '[.[] | {name,width,height,scale}]'
    hyprctl -i "$SIG" workspaces -j | jq '[.[] | {id,name,windows,tiledLayout}]'
    hyprctl -i "$SIG" layers -j | jq 'to_entries[] | {output:.key, layers:[.value.levels[][] | {namespace,x,y,w,h}]}'
    ;;
  kitty)        run_in_preview "kitty" ;;
  rofi)         run_in_preview "bash $DATA/bin/rofi-launch.sh drun" ;;
  windows)      run_in_preview "bash $DATA/bin/rofi-launch.sh window" ;;
  clipboard)    run_in_preview "bash $DATA/bin/clipboard-menu.sh" ;;
  keybinds)     run_in_preview "bash $DATA/bin/show-keybinds.sh" ;;
  notify)       run_in_preview "notify-send 'Static rice' 'Test notification from preview'" ;;
  dolphin)      run_in_preview "dolphin" ;;
  firefox)      run_in_preview "firefox" ;;
  code)         run_in_preview "code" ;;
  btop)         run_in_preview "kitty -e btop" ;;
  lock)         run_in_preview "hyprlock -c $CONF/hypr/hyprlock.conf" ;;
  unlock)       pkill -9 -f "hyprlock -c $CONF/hypr/hyprlock.conf" 2>/dev/null || true ;;
  logout-menu)  run_in_preview "bash $DATA/bin/logout-menu.sh" ;;
  opacity-up)   run_in_preview "bash $DATA/bin/hypr-opacity up" ;;
  opacity-down) run_in_preview "bash $DATA/bin/hypr-opacity down" ;;
  opacity-reset) run_in_preview "bash $DATA/bin/hypr-opacity reset" ;;
  screenshot)   run_in_preview "bash $DATA/bin/screenshot.sh snip" ;;
  screenshot-full) run_in_preview "bash $DATA/bin/screenshot.sh full" ;;
  exit)         hyprctl -i "$SIG" dispatch 'hl.dsp.exit()' >/dev/null 2>&1 ;;
  *)
    echo "usage: $0 {status|kitty|rofi|windows|clipboard|keybinds|notify|dolphin|firefox|code|btop|lock|unlock|logout-menu|screenshot|screenshot-full|opacity-up|opacity-down|opacity-reset|exit}" >&2
    exit 2
    ;;
esac
