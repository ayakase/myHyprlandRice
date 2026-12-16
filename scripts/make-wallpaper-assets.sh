#!/usr/bin/env bash
# Regenerate the rofi wallpaper assets from the main wallpaper.
#
# rofi's style_1.rasi reads two files next to the theme:
#   wall.thmb  1000x667 sharp thumbnail
#   wall.blur   450x300 heavy blur used behind the window
#
# Usage:
#   bash scripts/make-wallpaper-assets.sh [source-image]
#
# Default source: home/.local/share/static-rice/assets/wallpaper.jpg
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
ASSETS="$REPO/home/.local/share/static-rice/assets"
SRC="${1:-$ASSETS/wallpaper.jpg}"

[ -f "$SRC" ] || { echo "Missing source image: $SRC" >&2; exit 1; }
command -v magick >/dev/null || { echo "ImageMagick (magick) is required." >&2; exit 1; }

magick "$SRC" -resize '1000x667^' -gravity center -extent 1000x667 \
  -strip -quality 88 "$ASSETS/wall.thmb"

magick "$SRC" -resize '450x300^' -gravity center -extent 450x300 \
  -blur 0x6 -strip -quality 85 "$ASSETS/wall.blur"

echo "Updated:"
echo "  $ASSETS/wall.thmb"
echo "  $ASSETS/wall.blur"
