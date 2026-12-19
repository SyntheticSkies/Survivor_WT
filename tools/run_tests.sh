#!/usr/bin/env bash
# Runs all headless checks. Fails if a check fails OR Godot prints any script/engine error.
# Usage: tools/run_tests.sh   (from the repo root; needs `godot` or GODOT=/path/to/godot)
set -u
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
status=0

run() {
  local name="$1"; shift
  echo "=== $name"
  local out
  out="$(timeout 120 "$GODOT" --headless --path . "$@" 2>&1)"
  local code=$?
  echo "$out" | grep -vE '^Godot Engine|^$'
  if [ $code -eq 124 ]; then echo ">>> $name: TIMEOUT (script probably failed to load and the game ran instead)"; status=1
  elif [ $code -ne 0 ]; then echo ">>> $name: exit code $code"; status=1; fi
  if echo "$out" | grep -qE 'SCRIPT ERROR|^ERROR'; then echo ">>> $name: errors in output"; status=1; fi
}

"$GODOT" --headless --path . --import >/dev/null 2>&1
run "project config" -s res://tools/check_project.gd
run "gameplay simulation (Monk)" --fixed-fps 60 -s res://tools/sim_test.gd -- --class=0
run "gameplay simulation (Elementalist)" --fixed-fps 60 -s res://tools/sim_test.gd -- --class=1

echo
[ $status -eq 0 ] && echo "ALL TESTS PASSED" || echo "TESTS FAILED"
exit $status
