#!/usr/bin/env bash
# Render the studio film set without opening Blender.
set -euo pipefail

if [[ "${1:-}" == "open" ]]; then
  shift
  exec "$BLENDER_BIN" "$@"
fi
exec "$BLENDER_BIN" --background --factory-startup --python-exit-code 1 \
  --python "$STUDIO_ROOT/tools/blender/film_set.py" -- "$@"
