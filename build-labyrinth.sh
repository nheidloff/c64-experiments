#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$ROOT_DIR/labyrinth"
BUILD_DIR="$SOURCE_DIR/build"
SOURCE="$SOURCE_DIR/labyrinth.s"
CONFIG="$SOURCE_DIR/labyrinth.cfg"
OBJECT="$BUILD_DIR/labyrinth.o"
GAME="$BUILD_DIR/labyrinth.prg"
MAP="$BUILD_DIR/labyrinth.map"
CARTRIDGE_SOURCE="$SOURCE_DIR/labyrinth-cart-loader.s"
CARTRIDGE_CONFIG="$SOURCE_DIR/labyrinth-cart-loader.cfg"
CARTRIDGE_OBJECT="$BUILD_DIR/labyrinth-cart-loader.o"
CARTRIDGE_BINARY="$BUILD_DIR/labyrinth-cart-loader.bin"
CARTRIDGE_BUILDER="$ROOT_DIR/make-labyrinth-crt.py"
CARTRIDGE="$BUILD_DIR/labyrinth.crt"

for command_name in ca65 ld65 python3; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Missing required command: $command_name. Run ./setup.sh first." >&2
    exit 1
  fi
done

mkdir -p "$BUILD_DIR"

echo "Building Commodore 64 Labyrinth..."
ca65 --cpu 6502 "$SOURCE" -o "$OBJECT"
ld65 -C "$CONFIG" "$OBJECT" -o "$GAME" -m "$MAP"

if [[ ! -s "$GAME" ]]; then
  echo "Build completed without producing the expected PRG: $GAME" >&2
  exit 1
fi

LOAD_ADDRESS="$(od -An -tu1 -N2 "$GAME" | awk 'NF {printf "$%02x%02x", $2, $1; exit}')"
if [[ "$LOAD_ADDRESS" != '$0801' ]]; then
  echo "Unexpected PRG load address: $LOAD_ADDRESS (expected \$0801)" >&2
  exit 1
fi

PRG_FILE_SIZE="$(wc -c < "$GAME")"
PRG_PAYLOAD_SIZE=$((PRG_FILE_SIZE - 2))
PRG_END=$((0x0801 + PRG_PAYLOAD_SIZE))

if (( PRG_PAYLOAD_SIZE <= 0 || PRG_END > 0x10000 )); then
  echo "Runnable PRG does not fit in C64 memory: $GAME" >&2
  exit 1
fi

ca65 \
  -D "PRG_PAYLOAD_SIZE=$PRG_PAYLOAD_SIZE" \
  -D "PRG_END=$PRG_END" \
  "$CARTRIDGE_SOURCE" \
  -o "$CARTRIDGE_OBJECT"
ld65 \
  -C "$CARTRIDGE_CONFIG" \
  "$CARTRIDGE_OBJECT" \
  -o "$CARTRIDGE_BINARY"
python3 "$CARTRIDGE_BUILDER" "$CARTRIDGE_BINARY" "$GAME" "$CARTRIDGE"

if [[ ! -s "$CARTRIDGE" ]]; then
  echo "Build completed without producing the autostart cartridge: $CARTRIDGE" >&2
  exit 1
fi

echo
echo "Built runnable game: $GAME"
echo "Built autostart game: $CARTRIDGE"
