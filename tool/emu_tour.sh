#!/usr/bin/env bash
# The Android twin of tool/sim_tour.sh (PLAN.md Phase 11.1): runs an
# integration test on the running emulator, saving a screenshot at every
# `SHOT:name` line the test prints and a screen recording of the run
# (screenrecord stops at 3 minutes: long tours keep the first 3).
# A `TAP_ALERT:label` line presses that button of a system dialog (the
# notification permission: "Allow" / "Don’t Allow" → Android's "Allow" /
# "Don't allow"), found by its text with uiautomator. `TAP_AT:` lines
# (iOS device points) are ignored.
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
  if [[ "$line" == *"EXCEPTION CAUGHT"* && ! -f "$OUT/failure.png" ]]; then
    adb -s "$DEVICE" exec-out screencap -p >"$OUT/failure.png" 2>/dev/null || true
  fi
  if [[ "$line" == *TAP_ALERT:* ]]; then
    label=${line##*TAP_ALERT:}
    adb -s "$DEVICE" exec-out screencap -p >"$OUT/alert.png" 2>/dev/null || true
    for _ in 1 2 3 4 5; do
      # A failed dump (the screen still changing) leaves the last one behind:
      # remove it so an old screen is never tapped.
      adb -s "$DEVICE" shell rm -f /sdcard/ui.xml
      adb -s "$DEVICE" shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
      point=$(adb -s "$DEVICE" exec-out cat /sdcard/ui.xml 2>/dev/null | python3 -c '
import re, sys
want = sys.argv[1].replace("’", "'"'"'").lower()
for m in re.finditer(r"text=\"([^\"]*)\"[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"", sys.stdin.read()):
    if m.group(1).replace("’", "'"'"'").lower() == want:
        x1, y1, x2, y2 = map(int, m.groups()[1:])
        print((x1 + x2) // 2, (y1 + y2) // 2)
        break
' "$label")
      if [[ -n "$point" ]]; then
        adb -s "$DEVICE" shell input tap $point
        echo "tapped $label at $point"
        break
      fi
      sleep 1
    done
  fi
done
