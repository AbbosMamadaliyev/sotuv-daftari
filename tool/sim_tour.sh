#!/usr/bin/env bash
# Runs an integration test on the iPhone 17 Pro Max simulator, saving a
# simulator screenshot (keyboard and system UI included) at every `SHOT:name`
# line the test prints, and a screen recording of the whole run. A
# `TAP_ALERT:label` line presses that button of a system alert (simctl can't
# grant notification permission); a `TAP_AT:x,y[,shot]` line taps system UI
# (share sheet, file picker) at those device points, screenshotting it first.
#
#   tool/sim_tour.sh integration_test/catalog_tour_test.dart OUT_DIR [--dart-define=…]
set -euo pipefail
SIM=AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB
TARGET=$1
OUT=$2
shift 2
mkdir -p "$OUT"
# A target that doesn't compile makes `flutter drive` run the app already
# installed (an older test) instead: refuse to start.
dart analyze --no-fatal-warnings "$TARGET" >/dev/null || {
  dart analyze --no-fatal-warnings "$TARGET"
  exit 1
}
xcrun simctl io "$SIM" recordVideo --codec h264 --force "$OUT/tour.mov" &
REC=$!
trap 'kill -INT $REC 2>/dev/null; wait $REC 2>/dev/null || true' EXIT
flutter drive -d "$SIM" --driver=test_driver/integration_test.dart \
  --target="$TARGET" "$@" 2>&1 | while IFS= read -r line; do
  echo "$line"
  if [[ "$line" == *SHOT:* ]]; then
    name=${line##*SHOT:}
    xcrun simctl io "$SIM" screenshot "$OUT/$name.png" >/dev/null 2>&1 || true
  fi
  if [[ "$line" == *TAP_ALERT:* ]]; then
    # A system alert (notification permission): press its button by name.
    "$(dirname "$0")/sim_tap_alert.sh" "${line##*TAP_ALERT:}" "$OUT/alert.png" || true
  fi
  if [[ "$line" == *TAP_AT:* ]]; then
    IFS=, read -r x y shot <<<"${line##*TAP_AT:}"
    "$(dirname "$0")/sim_tap.sh" "$x" "$y" "${shot:+$OUT/$shot.png}" || true
  fi
done
