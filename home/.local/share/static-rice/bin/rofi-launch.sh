#!/usr/bin/env bash
# Static rofi launcher: drun (apps) or window mode, with the frozen HyDE style 1.
set -u
DATA="${STATIC_RICE_DATA:-$(cd "$(dirname "$0")/.." && pwd)}"
CONF="${STATIC_RICE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}}"
THEME="$CONF/rofi/style_1.rasi"
MODE="${1:-drun}"

exec rofi -show "$MODE" -theme "$THEME" -show-icons -i
