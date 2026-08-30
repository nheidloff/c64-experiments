# c64-experiments

Note from author (Niklas): I've played with agentic software development tools like Claude Code, Codex, Gemini, etc. to learn how to build an assembly based application based on an old technology without having to write a single line of code. This paragraph is the only exception :)

This is an independent fan project and is not affiliated with or endorsed by Commodore. Commodore and Commodore 64 are trademarks of their respective owners. Developed and curated by Niklas Heidloff with assistance from Claude Code, Codex, and Gemini. Unless stated otherwise, the source code, game artwork, documentation, and generated game binaries are licensed under the MIT License. Third-party trademarks remain the property of their owners.

**Labyrinth for the Commodore 64**

Labyrinth is a small, one-level maze game written in 6502 assembly for
the Commodore 64. Guide a hardware-sprite adventurer through the blue maze and
reach the shaded pile of gold ingots — while two monsters hunt you through the
same passages.

The hero has three lives and a gun. A monster that catches you costs a life; a
monster you shoot is gone until you lose one. Everything glides a few pixels per
frame and turns only on a cell boundary, so the maze is built from wide,
sprite-sized passages rather than single characters.

The project builds both a BASIC-compatible PRG and an autostart Magic Desk
cartridge. The included macOS launcher runs the cartridge in VirtualC64.

<kbd><img src="screenshots/screen1.png" /></kbd>

<kbd><img src="screenshots/screen2.png" /></kbd>

## Play

On macOS, install the toolchain and build the game:

```sh
./setup.sh
```

Then launch it:

```sh
./play-labyrinth.sh
```

Click inside the C64 display before using the keyboard.

| Action | Key |
| --- | --- |
| Move | Arrow keys |
| Alternative movement | `W`, `A`, `S`, `D` |
| Shoot | Space |
| Restart after winning or losing | `R` |

A direction is latched rather than applied once, so a single press keeps the
hero walking until a wall stops them. Shots travel in the direction the hero
last moved, and only one is in flight at a time.

The equivalent convenience commands are `make setup`, `make build`, and
`make play`.

## Build

If cc65 and Python 3 are already installed, build without running the full
macOS setup:

```sh
./build-labyrinth.sh
```

Build products are written to `labyrinth/build/`:

```text
labyrinth.prg  BASIC-compatible C64 program
labyrinth.crt  autostart cartridge used by the launcher
labyrinth.map  linker map
```

The build requires `ca65` and `ld65` from
[cc65](https://cc65.github.io/) plus Python 3. The launcher additionally
requires macOS and [VirtualC64](https://dirkwhoffmann.github.io/virtualc64/).

## Source layout

| Path | Purpose |
| --- | --- |
| `labyrinth/labyrinth.s` | Game logic, maze data, rendering, and controls |
| `labyrinth/labyrinth.cfg` | PRG memory layout |
| `labyrinth/labyrinth-cart-loader.s` | Autostart cartridge bootstrap |
| `labyrinth/labyrinth-cart-loader.cfg` | Cartridge ROM layout |
| `build-labyrinth.sh` | Reproducible build and validation |
| `make-labyrinth-crt.py` | Magic Desk CRT packager |
| `play-labyrinth.sh` | VirtualC64 launcher |

See [Architecture.md](Architecture.md) for the build pipeline and runtime
loading model.

## Troubleshooting

- If a required build command is missing, run `./setup.sh` again.
- If VirtualC64 reports missing ROMs, install its bundled free ROM replacements
  from the ROM settings, or provide ROM images you are authorized to use. This
  project's setup script does not download or copy ROM images.
- If macOS blocks automatic cartridge attachment, allow the invoking terminal
  under **System Settings > Privacy & Security > Accessibility** and retry.
- Quit VirtualC64 with `Command-Q`.
