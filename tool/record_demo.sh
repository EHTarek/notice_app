#!/usr/bin/env bash
# Records the demo walkthrough on an iOS simulator and refreshes the
# screenshots in docs/screenshots/.
#
#   tool/record_demo.sh <simulator-udid>
#
# Needs: Xcode simulator (booted), ffmpeg.
set -euo pipefail

SIM="${1:?usage: tool/record_demo.sh <simulator-udid>}"
LOG="$(mktemp)"
RAW="$(mktemp -t demo).mov"

flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/demo_walkthrough_test.dart \
  -d "$SIM" >"$LOG" 2>&1 &
DRIVE=$!

# Start recording only once the app is about to launch (skips the build).
until grep -q DEMO_RECORDING_START "$LOG"; do
  kill -0 "$DRIVE" 2>/dev/null || { cat "$LOG"; exit 1; }
  sleep 0.2
done
xcrun simctl io "$SIM" recordVideo --codec=h264 --force "$RAW" &
REC=$!

until grep -q DEMO_RECORDING_END "$LOG"; do
  kill -0 "$DRIVE" 2>/dev/null || break
  sleep 0.2
done
sleep 1
kill -INT "$REC"
wait "$REC" || true
wait "$DRIVE" || { tail -40 "$LOG"; exit 1; }

ffmpeg -loglevel error -y -i "$RAW" \
  -vf "scale=-2:1280,fps=30" -c:v libx264 -crf 28 -preset slow \
  -pix_fmt yuv420p -an -movflags +faststart docs/demo.mp4
rm -f "$RAW"
tail -5 "$LOG"
echo "Saved docs/demo.mp4 and docs/screenshots/"
