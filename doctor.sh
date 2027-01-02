#!/usr/bin/env bash
# Report what is installed and what is missing. Started by ./studio doctor.
set -uo pipefail

missing=0
check() { # label command...
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    printf '  ok       %s\n' "$label"
  else
    printf '  MISSING  %s\n' "$label"
    missing=1
  fi
}

echo "Tools"
check "ffmpeg" ffmpeg -version
check "blender" test -x "$BLENDER_BIN"
check "manim" test -x "$STUDIO_ROOT/tools/manim/.venv/bin/manim"
check "three.js" test -d "$STUDIO_ROOT/tools/threejs/node_modules/three"
check "node LTS $NODE_VERSION, for hyperframes and three.js" test "$(node --version)" = "v$NODE_VERSION"
check "comfyui" test -x "$STUDIO_TOOLS_DIR/ComfyUI/.venv/bin/comfy"
check "wan, text to video" test -x "$STUDIO_TOOLS_DIR/FastVideo/.venv/bin/python"
check "wan, image to video" test -x "$STUDIO_TOOLS_DIR/mlx-video/.venv/bin/python"
check "chatterbox" test -x "$STUDIO_TOOLS_DIR/Chatterbox/.venv/bin/python"
check "whisperx" test -x "$STUDIO_TOOLS_DIR/WhisperX/.venv/bin/whisperx"
check "moviepy" test -d "$STUDIO_ROOT/tools/moviepy/.venv"
check "losslesscut" test -d /Applications/LosslessCut.app

echo "Models"
check "wan, text to video" test -f "$WAN_TEXT_MODEL/vae/diffusion_pytorch_model.safetensors" -a -f "$WAN_TEXT_MODEL/mlx_dit.safetensors"
check "wan, image to video" test -f "$WAN_IMAGE_MODEL/t5_encoder.safetensors" -a -f "$WAN_IMAGE_MODEL/model.safetensors" -a -f "$WAN_IMAGE_MODEL/vae.safetensors"
check "flux" test -f "$COMFYUI_MODELS/diffusion_models/flux-2-klein-4b.safetensors" -a -f "$COMFYUI_MODELS/text_encoders/qwen_3_4b.safetensors" -a -f "$COMFYUI_MODELS/vae/flux2-vae.safetensors"
check "sdxl" test -f "$COMFYUI_MODELS/checkpoints/sd_xl_base_1.0.safetensors"
check "chatterbox" test -f "$CHATTERBOX_MODEL/model.safetensors" -a -f "$CHATTERBOX_MODEL/conds.safetensors"
check "whisper" test -f "$WHISPER_MODEL/model.bin" -a -f "$HINDI_TIMING_MODEL/pytorch_model.bin"

((missing == 0)) || echo "Fix what is missing: ./setup.sh"
exit "$missing"
