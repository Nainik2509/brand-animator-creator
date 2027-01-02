#!/usr/bin/env bash
# Voice-over in 23 languages, including Hindi. Free for commercial use.
set -euo pipefail
exec "$STUDIO_TOOLS_DIR/Chatterbox/.venv/bin/python" "$STUDIO_ROOT/tools/chatterbox/speak.py" "$@"
