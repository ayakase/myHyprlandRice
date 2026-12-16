#!/usr/bin/env bash
# Install this static rice into the current user's XDG directories.
# Backs up the existing files before copying. Does not delete anything.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}"
DATA="$DATA_ROOT/static-rice"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}"
BACKUP="$STATE/static-rice-backups"
TS="$(date +%Y%m%d-%H%M%S)"

mkdir -p "$CONF" "$DATA_ROOT" "$BACKUP"

BACKUP_FILE="$BACKUP/static-rice-preinstall-$TS.tar.gz"
tar -czf "$BACKUP_FILE" -P --ignore-failed-read \
  "$CONF/hypr" "$CONF/waybar" "$CONF/kitty" "$CONF/rofi" "$CONF/dunst" \
  "$CONF/gtk-3.0" "$CONF/gtk-4.0" "$CONF/qt5ct" "$CONF/qt6ct" \
  "$CONF/Kvantum" "$CONF/wlogout" "$CONF/kdeglobals" \
  "$DATA" 2>/dev/null || true
echo "Backup: $BACKUP_FILE"

if [ -d "$CONF/hyde" ] || [ -f "$CONF/hypr/hyprland.lua" ]; then
  echo "Note: an existing HyDE/Hyprland config was found; its files were backed up."
fi

cp -a "$REPO/home/.config/." "$CONF/"
mkdir -p "$DATA"
cp -a "$REPO/home/.local/share/static-rice/." "$DATA/"

# Keep the GTK4 link valid even when XDG_DATA_HOME is not ~/.local/share.
GTK4_TARGET="$DATA/themes/Catppuccin-Macchiato/gtk-4.0"
if [ -e "$GTK4_TARGET" ]; then
  ln -sfn "$(realpath --relative-to="$CONF" "$GTK4_TARGET")" "$CONF/gtk-4.0"
fi

# Record exactly what was installed so uninstall can be targeted.
(
  cd "$REPO/home"
  find . -type f -o -type l | sed 's#^\./##' | sort
) >"$DATA/installed-files.txt"

find "$DATA/bin" -maxdepth 1 -type f \( -name '*.sh' -o -name 'hypr-opacity' \) -exec chmod 755 {} +
find "$DATA/waybar/scripts" -maxdepth 1 -name '*.py' -exec chmod 755 {} +

echo
echo "Installed to:"
echo "  config : $CONF"
echo "  data   : $DATA"
echo
echo "Next: log out and start Hyprland with the static config, or test nested:"
echo "  bash $REPO/scripts/test-parallel.sh"
echo
echo "Rollback: keep the backup above. Remove later with:"
echo "  bash $REPO/uninstall.sh --yes"
