#!/usr/bin/env bash
# Exports every assets/sprites/**/*.aseprite next to the source file:
#   <name>.png / <name>.json   merged sprite sheet (+ frames/tags)
#   <name>_<layer>.png         one PNG per layer, only for files with layers named
#                              under / progress / over (UI bars)
# Godot imports the PNGs. Run after saving in Aseprite.
# Usage: tools/export_sprites.sh   (ASEPRITE=/path/to/Aseprite.exe to override)
set -eu
ASEPRITE="${ASEPRITE:-/c/Program Files (x86)/Steam/steamapps/common/Aseprite/Aseprite.exe}"
cd "$(dirname "$0")/.."
find assets/sprites -name '*.aseprite' | while read -r src; do
  base="${src%.aseprite}"
  "$ASEPRITE" -b "$src" --sheet "$base.png" --data "$base.json" \
    --format json-array --sheet-type horizontal --list-tags >/dev/null
  echo "exported $base.png"
  layers="$("$ASEPRITE" -b --list-layers "$src" | tr -d '\r')"
  if echo "$layers" | grep -qx "progress"; then
    for layer in under progress over; do
      if echo "$layers" | grep -qx "$layer"; then
        "$ASEPRITE" -b --layer "$layer" "$src" --save-as "${base}_${layer}.png" >/dev/null
        echo "  layer $layer -> ${base}_${layer}.png"
      fi
    done
  fi
done
