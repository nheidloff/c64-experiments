.segment "RODATA"

splash_title_text:
    .byte "LABYRINTH FOR THE COMMODORE 64", 0
splash_language_text:
    .byte "BUILT WITH 6502 ASSEMBLY LANGUAGE", 0
splash_rules_text:
    .byte "TWO MONSTERS HUNT YOU - SHOOT BACK", 0
splash_author_text:
    .byte "BY NIKLAS HEIDLOFF", 0
splash_prompt_text:
    .byte "PRESS ANY KEY TO ENTER THE MAZE", 0
title_text:
    .byte "LABYRINTH", 0
lives_text:
    .byte "LIVES", 0
help_text:
    .byte "ARROWS OR WASD MOVE - SPACE SHOOTS", 0
win_text:
    .byte "YOU FOUND THE GOLD! PRESS R TO REPLAY", 0
win_text_end:
game_over_text:
    .byte "THE MONSTERS GOT YOU - PRESS R TO RETRY", 0
game_over_text_end:

    ; A message that runs past column 39 wraps onto the next screen row.
    .assert MESSAGE_COL + win_text_end - win_text - 1 <= 40, error, "the win message does not fit on one row"
    .assert MESSAGE_COL + game_over_text_end - game_over_text - 1 <= 40, error, "the game over message does not fit on one row"

; A looping layout rather than a perfect maze: with two monsters chasing, the
; hero needs circuits to escape around instead of dead ends to be cornered in.
; The outer ring's column 1 and row 1 used to run uninterrupted from a
; monster's corner straight to the hero's, letting a monster reach the hero
; in a handful of frames. Column 1 is now walled off inside each pillar row,
; so getting from one side of the maze to the other means detouring through
; the pillar gaps instead of sprinting down the edge.
maze_data:
    .byte "####################"
    .byte "#                  #"
    .byte "#### ## ## ## ## # #"
    .byte "#                  #"
    .byte "#### ### ## ### ## #"
    .byte "#                  #"
    .byte "#### ## #### ## ## #"
    .byte "#                  #"
    .byte "#                 $#"
    .byte "####################"
maze_data_end:

    .assert maze_data_end - maze_data = GRID_WIDTH * GRID_HEIGHT, error, "maze dimensions do not match"

; Hero, monster A, monster B. Monster A no longer shares the hero's row, and
; monster B no longer has a straight shot down column 1, so neither can rush
; the hero's corner on frame one.
actor_start_x:
    .byte 1, 18, 1
actor_start_y:
    .byte 1, 7, 8
actor_speed:
    .byte SPEED_HERO, SPEED_MONSTER, SPEED_MONSTER

dir_dx:
    .byte 0, 0, 0, $ff, 1
dir_dy:
    .byte 0, $ff, 1, 0, 0
dir_opposite:
    .byte DIR_NONE, DIR_DOWN, DIR_UP, DIR_RIGHT, DIR_LEFT
dir_bit:
    .byte 0, %0001, %0010, %0100, %1000
sprite_bit:
    .byte %00000001, %00000010, %00000100, %00001000
    .byte %00010000, %00100000, %01000000, %10000000

screen_row_lo:
    .repeat 25, row
        .byte <(SCREEN + row * 40)
    .endrepeat
screen_row_hi:
    .repeat 25, row
        .byte >(SCREEN + row * 40)
    .endrepeat

maze_row_lo:
    .repeat GRID_HEIGHT, row
        .byte <(maze_data + row * GRID_WIDTH)
    .endrepeat
maze_row_hi:
    .repeat GRID_HEIGHT, row
        .byte >(maze_data + row * GRID_WIDTH)
    .endrepeat

; Pixel origin of each grid cell. Lookup tables keep the frame loop free of
; multiplication, and the 16-bit X makes the ninth sprite bit fall out of the
; high byte instead of needing a column threshold.
cell_px_lo:
    .repeat GRID_WIDTH, col
        .byte <(VIC_SCREEN_X + col * CELL_PIXELS)
    .endrepeat
cell_px_hi:
    .repeat GRID_WIDTH, col
        .byte >(VIC_SCREEN_X + col * CELL_PIXELS)
    .endrepeat
cell_py:
    .repeat GRID_HEIGHT, row
        .byte <(VIC_SCREEN_Y + (MAZE_TOP + row * CELL_CHARS) * 8)
    .endrepeat
