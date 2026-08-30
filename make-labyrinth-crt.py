#!/usr/bin/env python3

"""Package Labyrinth's PRG as an autostart Magic Desk cartridge."""

from pathlib import Path
import struct
import sys


BANK_SIZE = 0x2000
CARTRIDGE_TYPE_MAGIC_DESK = 19


def main() -> int:
    if len(sys.argv) != 4:
        print("usage: make-labyrinth-crt.py LOADER PRG OUTPUT", file=sys.stderr)
        return 2

    loader_path, prg_path, output_path = map(Path, sys.argv[1:])
    loader = loader_path.read_bytes()
    prg = prg_path.read_bytes()

    if len(loader) != BANK_SIZE:
        raise SystemExit(f"loader must be exactly {BANK_SIZE} bytes: {loader_path}")
    if prg[:2] != b"\x01\x08":
        raise SystemExit(f"expected a PRG loading at $0801: {prg_path}")

    payload = prg[2:]
    banks = [loader]
    for offset in range(0, len(payload), BANK_SIZE):
        bank = payload[offset : offset + BANK_SIZE]
        banks.append(bank.ljust(BANK_SIZE, b"\xff"))

    if len(banks) > 16:
        raise SystemExit("Magic Desk cartridges support at most 16 banks")

    name = b"LABYRINTH".ljust(32, b"\x00")
    header = (
        b"C64 CARTRIDGE   "
        + struct.pack(">IHHBB", 0x40, 0x0100, CARTRIDGE_TYPE_MAGIC_DESK, 0, 1)
        + b"\x00" * 6
        + name
    )

    chips = bytearray()
    for bank_number, bank in enumerate(banks):
        chips.extend(b"CHIP")
        chips.extend(
            struct.pack(">IHHHH", 0x10 + BANK_SIZE, 0, bank_number, 0x8000, BANK_SIZE)
        )
        chips.extend(bank)

    output_path.write_bytes(header + chips)
    print(f"Built autostart cartridge: {output_path} ({len(banks)} banks)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
