#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL to capture.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
CAPTURE_SCRIPT="$RUNTIME_DIR/scripts/default-capture.mjs"

if [[ ! -f "$CAPTURE_SCRIPT" ]]; then
  echo "Capture runtime is unavailable: $CAPTURE_SCRIPT" >&2
  exit 75
fi
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# Strict mode treats browser-side application errors as rendering defects (exit 1).
CAPTURE_STRICT=1 /usr/bin/time -p node "$CAPTURE_SCRIPT"
