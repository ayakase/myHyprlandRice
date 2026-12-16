#!/usr/bin/env bash
# Static wlogout menu. In parallel-test mode only lock-preview / exit-preview
# are offered, so poweroff/reboot/suspend can never hit the live machine.
set -u
DATA="${STATIC_RICE_DATA:-$(cd "$(dirname "$0")/.." && pwd)}"
CONF="${STATIC_RICE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}}"

if pgrep -x wlogout >/dev/null 2>&1; then
  pkill -x wlogout
  exit 0
fi

if [ "${STATIC_RICE_TEST:-0}" = "1" ]; then
  LAYOUT="$CONF/wlogout/layout_test"
  COLS=2
else
  LAYOUT="$CONF/wlogout/layout_1"
  COLS=6
fi

exec wlogout --protocol layer-shell -b "$COLS" -c 0 -r 0 -m 0 \
  --layout "$LAYOUT" \
  --css "$CONF/wlogout/style_1.css"
