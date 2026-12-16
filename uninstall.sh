#!/usr/bin/env bash
# Remove only the files installed by install.sh, after backing them up.
# Usage: ./uninstall.sh --yes
set -euo pipefail

if [ "${1:-}" != "--yes" ]; then
  echo "This removes installed static-rice files. Run with --yes to confirm." >&2
  exit 1
fi

REPO="$(cd "$(dirname "$0")" && pwd)"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}"
DATA="$DATA_ROOT/static-rice"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}"
BACKUP="$STATE/static-rice-backups"
TS="$(date +%Y%m%d-%H%M%S)"
MANIFEST="$DATA/installed-files.txt"

if [ ! -f "$MANIFEST" ]; then
  echo "Manifest not found: $MANIFEST" >&2
  echo "Nothing was removed." >&2
  exit 1
fi

mkdir -p "$BACKUP"
BACKUP_FILE="$BACKUP/static-rice-preuninstall-$TS.tar.gz"
tar -czf "$BACKUP_FILE" -P --ignore-failed-read \
  "$CONF/hypr" "$CONF/waybar" "$CONF/kitty" "$CONF/rofi" "$CONF/dunst" \
  "$CONF/gtk-3.0" "$CONF/gtk-4.0" "$CONF/qt5ct" "$CONF/qt6ct" \
  "$CONF/Kvantum" "$CONF/wlogout" "$CONF/kdeglobals" \
  "$DATA" 2>/dev/null || true
echo "Backup: $BACKUP_FILE"

count=0
while IFS= read -r rel; do
  [ -n "$rel" ] || continue
  case "$rel" in
    .config/*) target="$CONF/${rel#.config/}" ;;
    .local/share/static-rice/*) target="$DATA/${rel#.local/share/static-rice/}" ;;
    *) continue ;;
  esac
  if [ -e "$target" ] || [ -L "$target" ]; then
    rm -f "$target"
    count=$((count + 1))
  fi
done <"$MANIFEST"

rm -f "$MANIFEST"
find "$CONF" "$DATA" -depth -type d -empty -delete 2>/dev/null || true
echo "Removed $count installed file(s)."
echo "Backup is available at: $BACKUP_FILE"
