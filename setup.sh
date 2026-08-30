#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIRTUALC64_APP="/Applications/VirtualC64.app"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This setup script is intended for macOS." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 is required." >&2
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required to install the C64 tools: https://brew.sh" >&2
  exit 1
fi

if ! command -v ca65 >/dev/null 2>&1 || ! command -v ld65 >/dev/null 2>&1; then
  echo "Installing cc65..."
  brew install cc65
fi

if [[ ! -d "$VIRTUALC64_APP" ]]; then
  echo "Installing VirtualC64..."
  brew install --cask virtualc64
fi

"$ROOT_DIR/build-labyrinth.sh"

echo
echo "Setup complete. Start the game with:"
echo "  $ROOT_DIR/play-labyrinth.sh"
