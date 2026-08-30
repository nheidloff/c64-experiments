#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIRTUALC64_APP="/Applications/VirtualC64.app"
VIRTUALC64_BIN="$VIRTUALC64_APP/Contents/MacOS/VirtualC64"
GAME="$ROOT_DIR/labyrinth/build/labyrinth.crt"
ATTACH_SCRIPT="$ROOT_DIR/attach-virtualc64-cartridge.applescript"

if [[ ! -x "$VIRTUALC64_BIN" ]]; then
  echo "VirtualC64 is missing. Run ./setup.sh first." >&2
  exit 1
fi

if [[ ! -s "$GAME" ]]; then
  "$ROOT_DIR/build-labyrinth.sh"
fi

echo "Starting Commodore 64 Labyrinth in VirtualC64..."
echo "Click the C64 display, then move the little adventurer with the macOS arrow keys or W/A/S/D."
echo "Reach the pile of gold to win. Press R after winning to play again."
echo "Quit the emulator with Command-Q."

if ! command -v osascript >/dev/null 2>&1; then
  echo "macOS osascript is required to control VirtualC64." >&2
  exit 1
fi

VIRTUALC64_PID="$(pgrep -x VirtualC64 | head -n 1 || true)"
STARTED_VIRTUALC64="no"

if [[ -z "$VIRTUALC64_PID" ]]; then
  open -a "$VIRTUALC64_APP"
  STARTED_VIRTUALC64="yes"

  for _ in {1..100}; do
    VIRTUALC64_PID="$(pgrep -x VirtualC64 | head -n 1 || true)"
    [[ -n "$VIRTUALC64_PID" ]] && break
    sleep 0.1
  done

  if [[ -z "$VIRTUALC64_PID" ]]; then
    echo "VirtualC64 did not start." >&2
    exit 1
  fi
fi

if ! /usr/bin/osascript "$ATTACH_SCRIPT" "$VIRTUALC64_PID" "$GAME" "$STARTED_VIRTUALC64"; then
  if [[ "$STARTED_VIRTUALC64" == "yes" ]]; then
    kill "$VIRTUALC64_PID" 2>/dev/null || true
  fi
  echo >&2
  echo "VirtualC64 could not be controlled automatically." >&2
  echo "If macOS denied UI scripting, allow your terminal Accessibility access in System Settings > Privacy & Security > Accessibility, then retry." >&2
  exit 1
fi
