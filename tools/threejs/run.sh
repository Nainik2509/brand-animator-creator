#!/usr/bin/env bash
# ./studio threejs live            Open the interactive scene in the browser
# ./studio threejs render OUT.mp4  Render the same scene to video
set -euo pipefail

project="$STUDIO_ROOT/tools/threejs"
case "${1:-}" in
  live) exec npm --prefix "$project" run dev -- --open /live.html ;;
  render)
    [[ $# -eq 2 ]] || { echo "Usage: ./studio threejs render OUT.mp4" >&2; exit 2; }
    mkdir -p "$(dirname "$2")"
    exec "$STUDIO_ROOT/studio" hyperframes render "$project" -o "$2"
    ;;
  *)
    sed -n '2,3s/^# //p' "${BASH_SOURCE[0]}"
    [[ -z "${1:-}" || "$1" == "--help" ]] && exit 0 || exit 2
    ;;
esac
