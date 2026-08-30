# Architecture

## Overview

Labyrinth is a one-level Commodore 64 maze game written in 6502 assembly, in
which a hero collects gold while two monsters hunt them and the hero shoots
back. The repository contains the game source, a cartridge bootstrap,
reproducible host build scripts, and a macOS launcher for VirtualC64.

```text
labyrinth/labyrinth.s
          |
          v
   ca65 + ld65
          |
          +--> labyrinth.prg
          |
          v
cartridge loader + Python packager
          |
          v
   labyrinth.crt
          |
          v
     VirtualC64
```

## Components

| Path | Responsibility |
| --- | --- |
| `labyrinth/labyrinth.s` | Game state, keyboard input, collision, screen drawing, and maze data |
| `labyrinth/labyrinth.cfg` | PRG load address and linker segment layout, including the sprite placement constraint |
| `labyrinth/labyrinth-cart-loader.s` | CBM80 bootstrap and banked ROM-to-RAM copy routine |
| `labyrinth/labyrinth-cart-loader.cfg` | 8 KiB cartridge bank layout |
| `build-labyrinth.sh` | Assembly, linking, output validation, and cartridge creation |
| `make-labyrinth-crt.py` | Magic Desk cartridge header, bank, and CHIP packet generation |
| `play-labyrinth.sh` | Builds when needed, starts VirtualC64, and attaches the cartridge |
| `attach-virtualc64-cartridge.applescript` | Drives VirtualC64's native cartridge chooser |
| `setup.sh` | Installs the macOS dependencies and builds the game |

Generated files live under `labyrinth/build/` and are intentionally excluded
from version control.

## Build pipeline

`build-labyrinth.sh` performs these steps:

1. Assemble `labyrinth.s` with `ca65` for the 6502 CPU.
2. Link it with `labyrinth.cfg` into a PRG and linker map.
3. Validate the PRG's `$0801` load address and its C64 address-space bounds.
4. Assemble a cartridge loader parameterized with the PRG size and end address.
5. Package the loader and PRG payload into a Magic Desk CRT.

The PRG begins with a BASIC line equivalent to `10 SYS2061`; the machine-code
entry point is `$080d`, which jumps over the sprite artwork into the code.

That layout is not cosmetic. To the VIC-II, the address range `$1000-$1fff`
mirrors the character generator ROM rather than RAM, so sprite data placed there
would be drawn as glyphs. `labyrinth.cfg` therefore links the `SPRITES` segment
immediately after the BASIC stub, well below `$1000`, and `labyrinth.s` asserts
that it stays there. Code and lookup tables are unaffected and may sit anywhere,
since only the VIC-II sees the ROM image.

## Runtime model

The CRT uses the standard CBM80 cartridge header. After reset, the bootstrap:

1. Runs the normal KERNAL hardware and memory initialization routines.
2. Copies its small bank-switching loader from ROM to RAM at `$0200`.
3. Copies the PRG payload from successive 8 KiB cartridge banks to `$0801`.
4. Disables the cartridge, updates BASIC's end pointer, and jumps to `$080d`.

The game then uses KERNAL `GETIN` for keyboard input and `CHROUT` to clear the
screen. Screen RAM, color RAM, and VIC-II registers are updated directly.

## Game model

The maze is a 13x7 grid of cells. One cell is three characters square, so a
passage is 24 pixels wide and a full-size hardware sprite fits it exactly. The
grid is drawn once per level by expanding each cell of `maze_data` into a 3x3
block of characters; `maze_data` itself is never modified, and it — not screen
RAM — is what collision tests read.

The hero, both monsters, and the hero's shot are four entries in one entity
table, indexed so that entity *n* is also hardware sprite *n*. They share a
single `move_entity` routine. An entity holds a cell, an offset in `0..23`
counting pixels travelled into that cell along its direction of travel, and a
speed that must divide 24. Directions may change only when the offset is zero.

| Entity | Sprite | Speed | Direction chosen by |
| --- | --- | --- | --- |
| Hero | 0 | 3 px/frame | the latched key, when the way is open |
| Monster A, B | 1, 2 | 2 px/frame | chase the hero, never reverse except in a dead end, ignore the chase on roughly one junction in four |
| Bullet | 3 | 6 px/frame | fixed at launch; absorbed by the first wall |

Sprites 4 and 5 are the two-tone gold pile, held behind the character layer so
the walls mask it.

The main loop runs once per video frame, paced by the KERNAL's jiffy counter at
`$a2` — the KERNAL IRQ is already running for keyboard scanning, so no raster
interrupt is installed. Each pass steps a small LFSR, drains the keyboard buffer
into a latched direction, moves all four entities, rewrites the sprite
registers, and then tests collisions in software against the pixel coordinates
it just computed. The VIC-II collision register is deliberately unused: with six
sprites on screen it cannot say which pair touched, and a false positive would
cost the player a life.

## Host setup

`setup.sh` is an idempotent macOS setup command. It installs cc65 and
VirtualC64 through Homebrew when needed, then builds the game. It does not
download or copy ROM images. Users can install VirtualC64's bundled free ROM
replacements from the emulator's ROM settings, or provide ROM images they are
authorized to use.

The launcher starts or reuses VirtualC64 and selects **Expansion > Attach
Cartridge** through macOS UI scripting. This may require Accessibility
permission for the invoking terminal.

## Making changes

- Edit `labyrinth/labyrinth.s` for gameplay, rendering, controls, text, colors,
  or maze layout.
- Edit `labyrinth/labyrinth.cfg` when changing the program's memory layout. Keep
  the `SPRITES` segment ahead of `CODE` so the artwork stays below `$1000`.
- Keep entity speeds as divisors of `CELL_PIXELS`; a speed that does not divide
  a cell would let an entity step past a boundary without ever aligning on it.
- Edit the cartridge loader and its config when changing startup or cartridge
  banking behavior.
- Run `make build` after changes. The build script checks the critical output
  format and memory constraints before reporting success.
