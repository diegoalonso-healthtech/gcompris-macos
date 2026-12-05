#!/usr/bin/env bash
# Launch the bundled app for a short time and fail on fatal QML or plugin errors.
set -uo pipefail

APP="$1"
BIN=$(find "$APP/Contents/MacOS" -maxdepth 1 -type f -perm -u+x | head -1)
LOG=smoke.log

echo "Launching $BIN"
"$BIN" > "$LOG" 2>&1 &
PID=$!
sleep 40
if kill -0 "$PID" 2>/dev/null; then
  echo "App still running after 40s: OK"
  kill "$PID" 2>/dev/null
  sleep 2
  kill -9 "$PID" 2>/dev/null
  RUNNING=1
else
  wait "$PID"
  echo "App exited early with code $?"
  RUNNING=0
fi

echo "== App log (last 150 lines) =="
tail -n 150 "$LOG"

if grep -E "module \".*\" is not installed|Cannot load library|Could not find the Qt platform plugin|QQmlApplicationEngine failed to load component|dyld\[.*\]: Library not loaded" "$LOG"; then
  echo "::error::Fatal loading errors found in the app log"
  exit 1
fi
if [ "$RUNNING" -ne 1 ]; then
  echo "::error::App did not stay running"
  exit 1
fi
echo "Smoke test passed"
