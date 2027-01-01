#!/usr/bin/env bash
# Render a Manim scene at the reel size.
set -euo pipefail

if [[ $# -lt 3 || "$1" == "--help" ]]; then
  echo "Usage: ./studio manim SCENE_FILE.py SceneName OUT.mp4 [manim options]"
  echo "Example: ./studio manim tools/manim/example.py ConceptReel output/concept.mp4"
  [[ "${1:-}" == "--help" ]] && exit 0 || exit 2
fi

scene_file="$1" scene_name="$2" out="$3"
shift 3
media="$(mktemp -d)"
trap 'rm -rf "$media"' EXIT

uv run --project "$STUDIO_ROOT/tools/manim" manim render "$scene_file" "$scene_name" \
  --resolution "$VIDEO_WIDTH,$VIDEO_HEIGHT" --fps "$VIDEO_FPS" \
  --media_dir "$media" --output_file clip --disable_caching "$@"

mkdir -p "$(dirname "$out")"
mv "$(find "$media/videos" -name clip.mp4 -print -quit)" "$out"
echo "$out"
