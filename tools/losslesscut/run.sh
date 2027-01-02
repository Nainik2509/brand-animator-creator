#!/usr/bin/env bash
# Open videos in LosslessCut to trim them by eye, without re-encoding.
set -euo pipefail

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  echo "Usage: ./studio losslesscut [FILE ...]"
  exit 0
fi
exec open -a LosslessCut "$@"
