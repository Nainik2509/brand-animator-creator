#!/usr/bin/env bash
# Install everything the studio needs on an Apple Silicon Mac.
# Safe to run again: finished steps are skipped and downloads resume.
#
#   ./setup.sh tools    Software only, about 7 GB
#   ./setup.sh models   AI model weights, about 68 GB
#   ./setup.sh          Both
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

# Two copies would write to the same files, so allow only one at a time.
if [[ -z "${SETUP_LOCKED:-}" ]]; then
  SETUP_LOCKED=1 exec lockf -k -t 0 "${TMPDIR:-/tmp}/studio-setup.lock" ./setup.sh "$@"
fi
set -a
source studio.env
set +a

clone() { # url folder git-ref
  git -C "$2" rev-parse --verify --quiet HEAD >/dev/null 2>&1 && return
  git init -q "$2"
  git -C "$2" fetch -q --depth 1 "$1" "$3"
  git -C "$2" -c advice.detachedHead=false checkout -q FETCH_HEAD
}

venv() { # folder python-version packages...
  local folder="$1" python="$2"
  shift 2
  mkdir -p "$folder"
  [[ -d "$folder/.venv" ]] || uv venv -q --python "$python" "$folder/.venv"
  (cd "$folder" && uv pip install -q --python .venv/bin/python "$@")
}

install_system() {
  local missing=()
  for formula in ffmpeg uv jq cairo pango pkgconf; do
    brew list --formula "$formula" >/dev/null 2>&1 || command -v "$formula" >/dev/null || missing+=("$formula")
  done
  ((${#missing[@]} == 0)) || brew install "${missing[@]}"
  [[ -x "$BLENDER_BIN" ]] || brew install --cask blender
  [[ -d /Applications/LosslessCut.app ]] || brew install --cask losslesscut
}

# Use the Node LTS pinned in .nvmrc: through nvm when present, else Homebrew.
install_node() {
  [[ "$(node --version 2>/dev/null)" == "v$NODE_VERSION" ]] && return
  local nvm="${NVM_DIR:-$HOME/.nvm}/nvm.sh"
  if [[ -s "$nvm" ]]; then
    bash -c 'source "$1" --no-use && nvm install "$2"' _ "$nvm" "$NODE_VERSION" >/dev/null
    PATH="$NODE_BIN:$PATH"
  else
    brew install "node@${NODE_VERSION%%.*}"
    PATH="$(brew --prefix "node@${NODE_VERSION%%.*}")/bin:$PATH"
  fi
}

install_manim() { uv sync -q --project tools/manim; }

install_moviepy() { uv sync -q --project tools/moviepy; }

install_web() { npm ci --silent --prefix tools/threejs; }

install_comfyui() {
  clone https://github.com/Comfy-Org/ComfyUI.git "$STUDIO_TOOLS_DIR/ComfyUI" "$COMFYUI_VERSION"
  venv "$STUDIO_TOOLS_DIR/ComfyUI" 3.13 torch torchvision torchaudio -r requirements.txt comfy-cli comfy-mcp
  cat >"$STUDIO_TOOLS_DIR/comfyui-models.yaml" <<YAML
studio:
  base_path: $COMFYUI_MODELS
  is_default: true
  checkpoints: checkpoints
  diffusion_models: diffusion_models
  text_encoders: text_encoders
  vae: vae
  loras: loras
YAML
}

install_wan_text() {
  clone https://github.com/hao-ai-lab/FastVideo.git "$STUDIO_TOOLS_DIR/FastVideo" "$FASTVIDEO_VERSION"
  venv "$STUDIO_TOOLS_DIR/FastVideo" 3.12 -e ".[mlx]"
}

install_wan_image() {
  local folder="$STUDIO_TOOLS_DIR/mlx-video" patch="$PWD/tools/wan/t5-memory.patch"
  clone https://github.com/Blaizzy/mlx-video.git "$folder" "$MLX_VIDEO_COMMIT"
  git -C "$folder" apply --reverse --check "$patch" 2>/dev/null || git -C "$folder" apply "$patch"
  venv "$folder" 3.12 -e .
}

install_whisperx() { venv "$STUDIO_TOOLS_DIR/WhisperX" 3.12 "whisperx==$WHISPERX_VERSION"; }

install_chatterbox() { venv "$STUDIO_TOOLS_DIR/Chatterbox" 3.12 "mlx-audio==$MLX_AUDIO_VERSION"; }

# Register the Blender and ComfyUI servers for AI agents that read .mcp.json.
write_agent_config() {
  cat >.mcp.json <<JSON
{
  "mcpServers": {
    "blender": {
      "command": "uvx",
      "args": ["mcp-for-blender==$MCP_FOR_BLENDER_VERSION"],
      "env": { "DISABLE_TELEMETRY": "true" }
    },
    "comfyui": {
      "command": "$STUDIO_TOOLS_DIR/ComfyUI/.venv/bin/comfy-mcp",
      "env": { "COMFY_BIN": "$STUDIO_TOOLS_DIR/ComfyUI/.venv/bin/comfy" }
    }
  }
}
JSON
}

# Run independent installs side by side; stop with an error if any one fails.
in_parallel() {
  local pids=() failed=0
  for step in "$@"; do
    { "$step" && echo "done: $step"; } &
    pids+=($!)
  done
  for pid in "${pids[@]}"; do wait "$pid" || failed=1; done
  return "$failed"
}

fetch_file() { # hugging-face-path destination
  [[ -f "$2" ]] && return
  mkdir -p "$(dirname "$2")"
  curl -fsSL -C - --retry 10 --retry-all-errors -o "$2.part" "https://huggingface.co/$1"
  mv "$2.part" "$2"
  echo "done: $(basename "$2")"
}

fetch_repo() { # hugging-face-repo revision folder
  local files file
  files="$(curl -fsSL "https://huggingface.co/api/models/$1/revision/$2" | jq -r '.siblings[].rfilename')"
  while IFS= read -r file; do
    fetch_file "$1/resolve/$2/$file" "$3/$file"
  done <<<"$files"
}

install_tools() {
  mkdir -p "$STUDIO_TOOLS_DIR"
  install_system
  install_node
  in_parallel install_manim install_moviepy install_web install_comfyui install_wan_text \
    install_wan_image install_whisperx install_chatterbox
  write_agent_config
}

install_models() {
  local file
  fetch_repo "$WAN_TEXT_REPO" "$WAN_TEXT_REVISION" "$WAN_TEXT_MODEL"
  fetch_file black-forest-labs/FLUX.2-klein-4B/resolve/main/flux-2-klein-4b.safetensors "$COMFYUI_MODELS/diffusion_models/flux-2-klein-4b.safetensors"
  fetch_file Comfy-Org/flux2-klein-4B/resolve/main/split_files/text_encoders/qwen_3_4b.safetensors "$COMFYUI_MODELS/text_encoders/qwen_3_4b.safetensors"
  fetch_file Comfy-Org/flux2-dev/resolve/main/split_files/vae/flux2-vae.safetensors "$COMFYUI_MODELS/vae/flux2-vae.safetensors"
  fetch_repo "$WAN_IMAGE_REPO" "$WAN_IMAGE_REVISION" "$WAN_IMAGE_MODEL"
  fetch_file stabilityai/stable-diffusion-xl-base-1.0/resolve/main/sd_xl_base_1.0.safetensors "$COMFYUI_MODELS/checkpoints/sd_xl_base_1.0.safetensors"
  fetch_repo "$CHATTERBOX_REPO" "$CHATTERBOX_REVISION" "$CHATTERBOX_MODEL"
  # Version 3 ships without a default voice, so use the one from version 2.
  fetch_file mlx-community/chatterbox-fp16/resolve/4923fcca09086356aeab5191a2348c5a17a23694/conds.safetensors "$CHATTERBOX_MODEL/conds.safetensors"
  fetch_repo "$WHISPER_REPO" "$WHISPER_REVISION" "$WHISPER_MODEL"
  # Skip this repository's language model: 2 GB that caption timing does not use.
  for file in config.json preprocessor_config.json special_tokens_map.json tokenizer_config.json vocab.json pytorch_model.bin; do
    fetch_file "$HINDI_TIMING_REPO/resolve/$HINDI_TIMING_REVISION/$file" "$HINDI_TIMING_MODEL/$file"
  done
}

case "${1:-all}" in
  tools) install_tools ;;
  models) install_models ;;
  all) install_tools && install_models ;;
  *) sed -n '2,7s/^# \{0,1\}//p' "$0"; exit 2 ;;
esac
echo "Setup finished. Check it: ./studio doctor"
