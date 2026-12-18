#!/usr/bin/env bash
# Exports every assets/sprites/**/*.aseprite to a PNG sprite sheet (+ JSON with frames/tags)
# next to the source file. Godot imports the PNG. Run after saving in Aseprite.
# Usage: tools/export_sprites.sh   (ASEPRITE=/path/to/Aseprite.exe to override)
set -eu
ASEPRITE="${ASEPRITE:-/c/Program Files (x86)/Steam/steamapps/common/Aseprite/Aseprite.exe}"
cd "$(dirname "$0")/.."
find assets/sprites -name '*.aseprite' | while read -r src; do
  base="${src%.aseprite}"
  "$ASEPRITE" -b "$src" --sheet "$base.png" --data "$base.json" \
    --format json-array --sheet-type horizontal --list-tags >/dev/null
  echo "exported $base.png"
done
