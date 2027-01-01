#!/usr/bin/env bash
# Pinned HyperFrames command line. Arguments pass straight through.
#   ./studio hyperframes init output/my-title --skip-skills
#   ./studio hyperframes preview output/my-title
#   ./studio hyperframes render output/my-title -o output/my-title.mp4
set -euo pipefail
exec npx --yes "hyperframes@$HYPERFRAMES_VERSION" "$@"
