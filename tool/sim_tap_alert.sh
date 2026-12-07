#!/usr/bin/env bash
# Presses a button of the notification-permission alert on the iPhone 17 Pro
# Max simulator (iOS 26.5): `sim_tap_alert.sh Allow|"Don’t Allow" [SHOT.png]`.
# simctl can't grant notifications, macOS accessibility can't see inside the
# simulator and the alert ignores the keyboard, so this clicks the Mac screen
# where the button is: the simulator's screen frame (accessibility) + the
# button's place in device points. Simulator comes to the front for a moment;
# the app that was in front gets the focus back. SHOT = a screenshot of the
# alert before the click.
set -uo pipefail
SIM=AEFEA9E8-1E5C-4AE5-9A98-BC02242866AB
LABEL=$1
SHOT=${2:-}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CLICK="$ROOT/build/tool/sim_click"
if [[ ! -x "$CLICK" || "$ROOT/tool/sim_click.swift" -nt "$CLICK" ]]; then
  mkdir -p "$(dirname "$CLICK")"
  swiftc -O "$ROOT/tool/sim_click.swift" -o "$CLICK" || exit 1
fi
# The alert's buttons on a 440 × 956 pt screen: side by side at y 559.
X=146
[[ "$LABEL" == "Allow" ]] && X=294
Y=559
sleep 2 # let the alert finish appearing
[[ -n "$SHOT" ]] && xcrun simctl io "$SIM" screenshot "$SHOT" >/dev/null 2>&1
osascript - "$CLICK" "$X" "$Y" <<'APPLESCRIPT'
on run argv
  set clickTool to item 1 of argv
  set px to (item 2 of argv) as real
  set py to (item 3 of argv) as real
  tell application "System Events" to set previous to name of first application process whose frontmost is true
  tell application "Simulator" to activate
  delay 0.6
  set screenFrame to missing value
  tell application "System Events" to tell process "Simulator"
    repeat with w in windows
      if name of w starts with "iPhone 17 Pro Max" then
        perform action "AXRaise" of w
        repeat with e in (UI elements of w)
          if role of e is "AXGroup" then
            set p to position of e
            set s to size of e
            if screenFrame is missing value or (item 1 of s) > (item 3 of screenFrame) then
              set screenFrame to {item 1 of p, item 2 of p, item 1 of s, item 2 of s}
            end if
          end if
        end repeat
      end if
    end repeat
  end tell
  if screenFrame is missing value then error "no iPhone 17 Pro Max window"
  set scale to (item 3 of screenFrame) / 440
  -- Whole points: a real would print with the Mac's decimal comma.
  set cx to round ((item 1 of screenFrame) + px * scale)
  set cy to round ((item 2 of screenFrame) + py * scale)
  delay 0.3
  do shell script quoted form of clickTool & " " & cx & " " & cy
  delay 0.3
  if previous is not "Simulator" then
    tell application "System Events" to set frontmost of process previous to true
  end if
end run
APPLESCRIPT
status=$?
echo "TAP_ALERT: clicked '$LABEL' (exit $status)"
