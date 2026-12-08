#!/usr/bin/env bash
# Presses a button of the notification-permission alert on the iPhone 17 Pro
# Max simulator (iOS 26.5): `sim_tap_alert.sh Allow|"Don’t Allow" [SHOT.png]`.
# simctl can't grant notifications and the alert ignores the keyboard, so
# tool/sim_tap.sh clicks where the button is. SHOT = a screenshot of the
# alert before the click.
set -uo pipefail
LABEL=$1
SHOT=${2:-}
# The alert's buttons on a 440 × 956 pt screen: side by side at y 559.
X=146
[[ "$LABEL" == "Allow" ]] && X=294
"$(dirname "$0")/sim_tap.sh" "$X" 559 "$SHOT"
echo "TAP_ALERT: clicked '$LABEL'"
