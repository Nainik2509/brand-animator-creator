#!/usr/bin/env bash
# Captions timed to the words of a voice track or video.
set -euo pipefail
exec "$STUDIO_TOOLS_DIR/WhisperX/.venv/bin/python" "$STUDIO_ROOT/tools/whisperx/captions.py" "$@"
