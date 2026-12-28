#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(/usr/bin/time -p realpath "$(dirname "$0")")"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}" "${CAPTURE_DIR:?Set CAPTURE_DIR for screenshots outside the project.}" "${RUNTIME_DIR:?RUNTIME_DIR is required for the managed browser runtime.}"
/usr/bin/time -p node -e 'const u=new URL(process.argv[1]); if (!/^https?:$/.test(u.protocol)) process.exit(1)' "$CAPTURE_URL"
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# The managed capture runtime opens the exact URL, waits for this rendered canvas,
# captures both viewports, and closes the browser in its finally block.
/usr/bin/time -p env CAPTURE_URL="$CAPTURE_URL" CAPTURE_DIR="$CAPTURE_DIR" CAPTURE_READY_SELECTOR="#game" CAPTURE_STRICT=1 node "$RUNTIME_DIR/scripts/default-capture.mjs"
for view in desktop mobile; do
  screenshot="$CAPTURE_DIR/final-$view.png"
  /usr/bin/time -p test -s "$screenshot"
  /usr/bin/time -p node -e 'const b=require("node:fs").readFileSync(process.argv[1]); if (b.length < 1000 || b.toString("hex",0,8)!=="89504e470d0a1a0a") process.exit(1)' "$screenshot"
done
