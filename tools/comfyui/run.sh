#!/usr/bin/env bash
# ./studio comfyui serve      Start ComfyUI in the browser
# ./studio comfyui image ...  Generate a keyframe through the running server
set -euo pipefail

command="${1:-}"
[[ $# -gt 0 ]] && shift
case "$command" in
  serve)
    cd "$STUDIO_TOOLS_DIR/ComfyUI"
    exec .venv/bin/python main.py --port "$COMFYUI_PORT" --disable-api-nodes \
      --extra-model-paths-config "$STUDIO_TOOLS_DIR/comfyui-models.yaml" "$@"
    ;;
  image)
    exec "$STUDIO_TOOLS_DIR/ComfyUI/.venv/bin/python" \
      "$STUDIO_ROOT/tools/comfyui/generate_image.py" "$@"
    ;;
  *)
    sed -n '2,3s/^# //p' "${BASH_SOURCE[0]}"
    [[ "$command" == "--help" || -z "$command" ]] && exit 0 || exit 2
    ;;
esac
