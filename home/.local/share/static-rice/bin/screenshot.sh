#!/usr/bin/env bash
# Screenshots with grim + slurp + satty. No HyDE / grimblast dependency.
# In test mode output goes to XDG_STATE_HOME/static-rice/screenshots, not ~/Pictures.
set -u
DATA="${STATIC_RICE_DATA:-$(cd "$(dirname "$0")/.." && pwd)}"
CONF="${STATIC_RICE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}}"
STATE="${STATIC_RICE_STATE:-${XDG_STATE_HOME:-$HOME/.local/state}/static-rice}"
mkdir -p "$STATE"

OUT="$HOME/Pictures"
if [ "${STATIC_RICE_TEST:-0}" = "1" ]; then
  OUT="$STATE/screenshots"
fi
mkdir -p "$OUT"
TARGET="$OUT/Screenshot-%Y%m%d-%H%M%S.png"

case "${1:-snip}" in
  snip)
    grim -g "$(slurp -d)" - | satty --filename - --output-filename "$TARGET"
    ;;
  freeze)
    grim - | satty --filename - --output-filename "$TARGET"
    ;;
  monitor)
    output=$(hyprctl monitors -j | jq -r '.[] | select(.focused == true) | .name' | head -n1)
    grim -o "${output:-eDP-2}" - | satty --filename - --output-filename "$TARGET"
    ;;
  full)
    grim - | satty --filename - --output-filename "$TARGET"
    ;;
  *)
    echo "usage: $0 {snip|freeze|monitor|full}" >&2
    exit 2
    ;;
esac
