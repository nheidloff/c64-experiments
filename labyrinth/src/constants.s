; ---------------------------------------------------------------------------
; Hardware
; ---------------------------------------------------------------------------

SCREEN          = $0400
COLOR_RAM       = $d800
SPRITE_POINTERS = SCREEN + $03f8
BORDER_COLOR    = $d020
BACKGROUND      = $d021
SPRITE_X_BASE   = $d000         ; sprite n: X at +2n, Y at +2n+1
SPRITE_X_MSB    = $d010
SPRITE_ENABLE   = $d015
SPRITE_Y_EXPAND = $d017
SPRITE_PRIORITY = $d01b
SPRITE_MULTICOLOR = $d01c
SPRITE_X_EXPAND = $d01d
SPRITE_COLOR_BASE = $d027
RASTER          = $d012
JIFFY           = $a2           ; KERNAL frame counter, incremented by its IRQ
CHROUT          = $ffd2
GETIN           = $ffe4

; ---------------------------------------------------------------------------
; Geometry
; ---------------------------------------------------------------------------

CELL_CHARS      = 2
CELL_PIXELS     = CELL_CHARS * 8
GRID_WIDTH      = 20
GRID_HEIGHT     = 10
MAZE_WIDTH      = GRID_WIDTH * CELL_CHARS
MAZE_HEIGHT     = GRID_HEIGHT * CELL_CHARS
MAZE_TOP        = 2             ; screen rows 2..22
MESSAGE_ROW     = 23
MESSAGE_COL     = 1

; Shared VIC-II origin: the pixel coordinate of the top-left screen character.
VIC_SCREEN_X    = 24
VIC_SCREEN_Y    = 50

GOLD_CELL_X     = 18
GOLD_CELL_Y     = 8
GOLD_SPRITE_X   = VIC_SCREEN_X + GOLD_CELL_X * CELL_PIXELS
GOLD_SPRITE_Y   = VIC_SCREEN_Y + (MAZE_TOP + GOLD_CELL_Y * CELL_CHARS) * 8

CHAR_SPACE      = $20
CHAR_GOLD       = $24           ; invisible collision marker for the gold
CHAR_HEART      = $53           ; one remaining life
CHAR_WALL       = $a0           ; reversed space: a solid block

COLOR_BLACK     = 0
COLOR_WHITE     = 1
COLOR_CYAN      = 3
COLOR_BLUE      = 6
COLOR_YELLOW    = 7
COLOR_ORANGE    = 8
COLOR_LIGHT_RED = 10
COLOR_LIGHT_GREEN = 13
COLOR_LIGHT_BLUE = 14

TITLE_COL       = 2
HELP_COL        = 3
LIVES_LABEL_COL = 28
LIVES_COL       = 34
MAX_LIVES       = 3

; ---------------------------------------------------------------------------
; Entities
; ---------------------------------------------------------------------------

; Entity index doubles as the hardware sprite number.
ENT_HERO        = 0
ENT_MONSTER_A   = 1
ENT_MONSTER_B   = 2
ENT_BULLET      = 3
ENT_COUNT       = 4
ACTOR_COUNT     = 3             ; hero plus both monsters; the bullet is spawned

SPRITE_GOLD_HIGHLIGHT = 4
SPRITE_GOLD_BASE      = 5
GOLD_SPRITE_MASK      = %00110000

; Pixels travelled per frame. Each must divide CELL_PIXELS so that an entity
; always lands exactly on a cell boundary.
SPEED_HERO      = 4
SPEED_MONSTER   = 1
SPEED_BULLET    = 8

DIR_NONE        = 0
DIR_UP          = 1
DIR_DOWN        = 2
DIR_LEFT        = 3
DIR_RIGHT       = 4

; Two entities count as touching when they overlap by more than a third of
; the visible sprite width (the drawn art is padded narrower than the fixed
; 24px hardware sprite canvas so it fits the passage), so a hit always looks
; like a hit.
HIT_DISTANCE    = 11
HIT_NEG         = 257 - HIT_DISTANCE

KEY_DOWN        = $11
KEY_RIGHT       = $1d
KEY_UP          = $91
KEY_LEFT        = $9d
KEY_FIRE        = $20

.segment "ZEROPAGE"
screen_ptr:     .res 2
color_ptr:      .res 2
maze_ptr:       .res 2
text_ptr:       .res 2
draw_color:     .res 1
rows_left:      .res 1
cell_rows_left: .res 1
temp_x:         .res 1
temp_y:         .res 1
temp_dir:       .res 1
tmp1:           .res 1
tmp2:           .res 1
tmp3:           .res 1
ent_index:      .res 1
lives:          .res 1
gold_taken:     .res 1
wanted_dir:     .res 1
hero_facing:    .res 1
hero_hit:       .res 1
level_won:      .res 1
rnd:            .res 1
legal_mask:     .res 1
chase_h:        .res 1
chase_v:        .res 1
h_dist:         .res 1
v_dist:         .res 1
sprite_msb:     .res 1
sprite_enable:  .res 1
