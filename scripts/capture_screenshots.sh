#!/usr/bin/env bash
# Saves one emulator screenshot per 'SHOT:<name>' logcat line written by the
# integration test (tag DINAM, see MainActivity's app.dinam/e2e channel).
# Run this in the background before `flutter test`, then `touch artifacts/.test-done`
# (or let the script stop on the 'DONE' marker) when the test ends.
#
#   bash scripts/capture_screenshots.sh [timeout-seconds]
set -u
out="artifacts/screenshots"
mkdir -p "$out"
done_file="artifacts/.test-done"
rm -f "$done_file"
timeout="${1:-1500}"
deadline=$(( $(date +%s) + timeout ))
seen=" "
while [ "$(date +%s)" -lt "$deadline" ]; do
  if [ -f "$done_file" ]; then break; fi
  # No -t here: it would cut the last N lines of the busy emulator log before
  # tag filtering; the DINAM tag keeps this to our own markers.
  # Markers come from the app.dinam/e2e channel (logcat tag DINAM); stdout
  # markers in integration-test.txt are a redundant fallback.
  names=$({ adb logcat -d -s DINAM:I 2>/dev/null | grep -o 'SHOT:[A-Za-z0-9._-]*'; grep -o 'DINAM_SHOT:[A-Za-z0-9._-]*' artifacts/integration-test.txt 2>/dev/null | sed 's/^DINAM_//'; } | sed 's/^SHOT://' | awk '!s[$0]++')
  for n in $names; do
    case "$seen" in *" $n "*) continue ;; esac
    seen="$seen$n "
    adb exec-out screencap -p > "$out/$n.png" 2>/dev/null || true
    echo "$(date -u +%H:%M:%S) captured screenshot $n"
  done
  if adb logcat -d -s DINAM:I 2>/dev/null | grep -q 'DONE'; then
    # Give the last captured screenshot a moment to flush, then stop.
    sleep 1
    break
  fi
  sleep 0.25
done
