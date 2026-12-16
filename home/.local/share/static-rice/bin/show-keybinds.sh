#!/usr/bin/env bash
# Show the static-rice keybind cheat sheet in rofi (replacement for hyde-shell keybinds_hint).
set -u
DATA="${STATIC_RICE_DATA:-$(cd "$(dirname "$0")/.." && pwd)}"
CONF="${STATIC_RICE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}}"
exec rofi -dmenu -i -p "Keybinds" -no-custom \
  -theme "$CONF/rofi/style_1.rasi" \
  -input "$DATA/bin/keybinds.txt"
