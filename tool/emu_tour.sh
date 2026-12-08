#!/usr/bin/env bash
# The Android twin of tool/sim_tour.sh (PLAN.md Phase 11.1): runs an
# integration test on the running emulator, saving a screenshot at every
# `SHOT:name` line the test prints and a screen recording of the run
# (screenrecord stops at 3 minutes: long tours keep the first 3).
# `TAP_ALERT:` / `TAP_AT:` lines (iOS system UI) are ignored here.
#
#   tool/emu_tour.sh integration_test/quick_add_tour_test.dart OUT_DIR [--dart-define=…]
set -euo pipefail
TARGET=$1
OUT=$2
shift 2
mkdir -p "$OUT"
DEVICE=$(adb devices | awk 'NR > 1 && $2 == "device" { print $1; exit }')
[[ -n "$DEVICE" ]] || { echo "no emulator running" >&2; exit 1; }
dart analyze --no-fatal-warnings "$TARGET" >/dev/null || {
  dart analyze --no-fatal-warnings "$TARGET"
  exit 1
}
adb -s "$DEVICE" shell rm -f /sdcard/tour.mp4
adb -s "$DEVICE" shell screenrecord --bit-rate 6000000 /sdcard/tour.mp4 &
REC=$!
finish() {
  adb -s "$DEVICE" shell pkill -INT screenrecord 2>/dev/null || true
  wait $REC 2>/dev/null || true
  sleep 1
  adb -s "$DEVICE" pull /sdcard/tour.mp4 "$OUT/tour.mp4" >/dev/null 2>&1 || true
}
trap finish EXIT
flutter drive -d "$DEVICE" --driver=test_driver/integration_test.dart \
  --target="$TARGET" "$@" 2>&1 | while IFS= read -r line; do
  echo "$line"
  if [[ "$line" == *SHOT:* ]]; then
    name=${line##*SHOT:}
    adb -s "$DEVICE" exec-out screencap -p >"$OUT/$name.png" 2>/dev/null || true
  fi
done
