#!/usr/bin/env bash
# Run a MoviePy edit script: ./studio moviepy SCRIPT.py [arguments]
set -euo pipefail

if [[ $# -eq 0 || "$1" == "--help" ]]; then
  echo "Usage: ./studio moviepy SCRIPT.py [arguments]"
  echo "Example: ./studio moviepy tools/moviepy/crossfade.py a.mp4 b.mp4 --out cut.mp4"
  [[ $# -gt 0 ]] && exit 0 || exit 2
fi
exec uv run --project "$STUDIO_ROOT/tools/moviepy" python "$@"
