#!/usr/bin/env bash
# cliphist + rofi clipboard picker, no HyDE clipboard wrapper.
set -u
DATA="${STATIC_RICE_DATA:-$(cd "$(dirname "$0")/.." && pwd)}"
CONF="${STATIC_RICE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}}"
THEME="$CONF/rofi/style_1.rasi"

choice=$(cliphist list | rofi -dmenu -display-columns 2 -i -p "Clipboard" -theme "$THEME") || exit 0
[ -n "${choice:-}" ] || exit 0
printf '%s' "$choice" | cliphist decode | wl-copy
