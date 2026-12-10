#!/usr/bin/env bash
# Turns a Figma export of a painted illustration (PNG, exactly the slot size) into its seed:
# a WebP whose edges fade out on a soft rounded plate. The paintings have a cream ground
# and white subjects, so cutting the ground out by colour eats the subjects; the faded
# plate melts into the light canvas and reads as a lit card in dark mode (ADR-0044).
# It writes the seed here, in the backend seed folder and in the pao_ui bundle.
#   design/illustrations/plate.sh <slot> <export.png>
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
slot="$1" src="$2"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
read -r w h < <(identify -format "%w %h\n" "$src")
side=$((w < h ? w : h))
feather=$((side * 3 / 100)) radius=$((side * 8 / 100))
convert -size "${w}x${h}" xc:black -fill white \
  -draw "roundrectangle $((feather * 2)),$((feather * 2)) $((w - 1 - feather * 2)),$((h - 1 - feather * 2)) $radius,$radius" \
  -blur "0x$feather" "$tmp/mask.png"
convert "$src" "$tmp/mask.png" -alpha off -compose CopyOpacity -composite "$tmp/plate.png"
convert "$tmp/plate.png" -define webp:alpha-quality=90 -quality 82 "$here/$slot.webp"
cp "$here/$slot.webp" "$root/Backend/database/seed/artwork/"
cp "$here/$slot.webp" "$root/Frontend/packages/pao_ui/assets/artwork/"
echo "wrote $slot.webp"
