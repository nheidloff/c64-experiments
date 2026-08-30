; Labyrinth - a small, one-level Commodore 64 maze game.
;
; The program is a normal BASIC-compatible PRG. The BASIC line runs the
; machine-code entry point at $080d. The launcher packages it in an autostart
; cartridge. Gameplay uses the KERNAL keyboard buffer,
; so VirtualC64's macOS arrow keys work without joystick emulation. WASD is
; accepted as a second control scheme.
;
; The maze is a 13x7 grid of cells. One cell is three characters wide and three
; characters tall, so a passage is 24 pixels across and a full-size hardware
; sprite fits it exactly. The hero, the two monsters and the hero's bullet are
; entries in one entity table and share a single movement routine; they glide
; a few pixels per frame and may only change direction on a cell boundary.
;
; The source is split into src/*.s modules, one per section below, joined by
; .include in the same order the sections used to appear in a single file.

.setcpu "6502"

.include "src/macros.s"
.include "src/constants.s"

.segment "LOADADDR"
    .word $0801

.segment "STARTUP"

; 10 SYS2061. The sprite artwork is linked immediately after this stub so that
; it stays below $1000, where the VIC-II still sees RAM; the SYS target is a
; jump over it into the code proper.
    .word basic_end
    .word 10
    .byte $9e, "2061", 0
basic_end:
    .word 0
entry:
    jmp start

.segment "CODE"

start:
    cld
    cli                         ; KERNAL IRQs scan the keyboard and tick JIFFY
    jsr show_splash

    ; The splash waits for a key press, so the raster line at that moment is a
    ; serviceable seed. The LFSR needs a non-zero state.
    lda RASTER
    ora #1
    sta rnd

restart:
    lda #0
    sta SPRITE_ENABLE
    lda #COLOR_BLUE
    sta BORDER_COLOR
    lda #COLOR_BLACK
    sta BACKGROUND

    ; Clear the text screen using the KERNAL, then install the level.
    lda #147
    jsr CHROUT
    jsr draw_maze

    lda #MAX_LIVES
    sta lives
    lda #0
    sta gold_taken
    jsr draw_labels

    jsr init_sprites
    jsr reset_actors
    jsr update_sprites
    jsr flush_keyboard

; ---------------------------------------------------------------------------
; Main loop: one pass per video frame
; ---------------------------------------------------------------------------

game_loop:
    jsr wait_tick
    jsr step_rnd
    jsr read_input
    jsr move_entities
    jsr update_sprites
    jsr check_collisions

    lda level_won
    beq @check_hero
    jmp won_level
@check_hero:
    lda hero_hit
    beq game_loop
    jmp hero_dies

; Spin until the KERNAL's jiffy counter changes. That IRQ fires once per frame
; near the top of the screen, so sprite registers are rewritten well before the
; raster reaches the maze.
wait_tick:
    lda JIFFY
@spin:
    cmp JIFFY
    beq @spin
    rts

; Y = number of frames to wait.
wait_frames:
    jsr wait_tick
    dey
    bne wait_frames
    rts

; An 8-bit Galois LFSR. Stepped once per frame; the monsters read it directly.
step_rnd:
    lda rnd
    asl
    bcc @store
    eor #$1d
@store:
    sta rnd
    rts

flush_keyboard:
    jsr GETIN
    bne flush_keyboard
    rts

.include "src/input.s"
.include "src/movement.s"
.include "src/monster_ai.s"
.include "src/sprites.s"
.include "src/collisions.s"
.include "src/lives.s"
.include "src/splash.s"
.include "src/text.s"
.include "src/maze.s"
.include "src/entities_state.s"
.include "src/data.s"
.include "src/sprite_art.s"
.include "src/build_checks.s"
