#!/usr/bin/env bash
# Wan 2.2 5B on Apple Silicon through MLX.
#   text only  -> FastMetal build (fast)
#   with image -> mlx-video build (slower, keeps the look of the image)
set -euo pipefail

usage() {
  cat <<'TEXT'
Usage: ./studio wan --prompt TEXT --out FILE.mp4 [options]

  --image FILE    Animate this image instead of starting from text
  --seconds N     Clip length, 1 to 5 (default 5, or 3 with --image)
  --size WxH      Multiples of 32 (default 704x1280, or 480x832 with --image)
  --steps N       Image mode only (default 30)
  --seed N        Repeatable result (default 1234)
  --fast          Text mode only: half the frames, then interpolate
TEXT
}

prompt="" out="" image="" seconds="" size="" steps=30 seed=1234 fast=false
while (($#)); do
  case "$1" in
    --prompt) prompt="$2"; shift 2 ;;
    --out) out="$2"; shift 2 ;;
    --image) image="$2"; shift 2 ;;
    --seconds) seconds="$2"; shift 2 ;;
    --size) size="$2"; shift 2 ;;
    --steps) steps="$2"; shift 2 ;;
    --seed) seed="$2"; shift 2 ;;
    --fast) fast=true; shift ;;
    -h | --help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done
[[ -n "$prompt" && -n "$out" ]] || { usage >&2; exit 2; }

if [[ -n "$image" ]]; then
  : "${seconds:=3}" "${size:=480x832}" # Full size takes about 7 minutes per second
else
  : "${seconds:=5}" "${size:=704x1280}"
fi
width="${size%x*}"
height="${size#*x}"
frames=$((seconds * 24 + 1)) # Wan needs 4n+1 frames at 24 fps
mkdir -p "$(dirname "$out")"
out="$(cd "$(dirname "$out")" && pwd)/$(basename "$out")"

if [[ -n "$image" ]]; then
  exec "$STUDIO_TOOLS_DIR/mlx-video/.venv/bin/python" -m mlx_video.models.wan_2.generate \
    --model-dir "$WAN_IMAGE_MODEL" --image "$image" --prompt "$prompt" \
    --width "$width" --height "$height" --num-frames "$frames" \
    --steps "$steps" --seed "$seed" --output-path "$out"
fi

args=(
  --mlx-checkpoint "$WAN_TEXT_MODEL" --text-encoder-root "$WAN_TEXT_MODEL"
  --vae-root "$WAN_TEXT_MODEL/vae" --prompt "$prompt"
  --width "$width" --height "$height" --num-frames "$frames"
  --seed "$seed" --output "$out"
)
if "$fast"; then args+=(--fast); fi
cd "$STUDIO_TOOLS_DIR/FastVideo"
exec .venv/bin/python examples/inference/basic/mlx_wan22_generate.py "${args[@]}"
