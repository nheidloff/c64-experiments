; ---------------------------------------------------------------------------
; Maze rendering
; ---------------------------------------------------------------------------

; Each grid cell becomes a CELL_CHARS square. A grid row is expanded once into
; row_chars and then blitted to CELL_CHARS identical screen rows.
draw_maze:
    lda #<maze_data
    sta maze_ptr
    lda #>maze_data
    sta maze_ptr + 1
    lda #0
    ldy #MAZE_TOP
    jsr point_to_xy
    lda #GRID_HEIGHT
    sta rows_left

draw_maze_grid_row:
    jsr build_row
    lda #CELL_CHARS
    sta cell_rows_left
draw_maze_screen_row:
    jsr blit_row
    jsr advance_screen_row
    dec cell_rows_left
    bne draw_maze_screen_row

    clc
    lda maze_ptr
    adc #GRID_WIDTH
    sta maze_ptr
    lda maze_ptr + 1
    adc #0
    sta maze_ptr + 1

    dec rows_left
    bne draw_maze_grid_row
    rts

build_row:
    lda #0
    sta temp_x                  ; destination character column
    ldy #0                      ; source grid column
build_row_cell:
    lda (maze_ptr),y
    ldx #CHAR_SPACE
    cmp #'#'
    bne build_row_not_wall
    ldx #CHAR_WALL
    bne build_row_emit          ; CHAR_WALL is non-zero, so always taken
build_row_not_wall:
    cmp #'$'
    bne build_row_emit
    ldx #CHAR_GOLD              ; an invisible marker; sprites draw the pile
build_row_emit:
    stx tmp1
    sty temp_y
    ldx #CELL_CHARS
build_row_span:
    ldy temp_x
    lda tmp1
    sta row_chars,y
    inc temp_x
    dex
    bne build_row_span
    ldy temp_y
    iny
    cpy #GRID_WIDTH
    bne build_row_cell
    rts

blit_row:
    ldy #MAZE_WIDTH - 1
blit_row_cell:
    lda row_chars,y
    sta (screen_ptr),y
    ldx #COLOR_BLACK
    cmp #CHAR_WALL
    bne blit_row_color
    ldx #COLOR_LIGHT_BLUE
blit_row_color:
    txa
    sta (color_ptr),y
    dey
    bpl blit_row_cell
    rts

advance_screen_row:
    clc
    lda screen_ptr
    adc #40
    sta screen_ptr
    lda screen_ptr + 1
    adc #0
    sta screen_ptr + 1
    clc
    lda color_ptr
    adc #40
    sta color_ptr
    lda color_ptr + 1
    adc #0
    sta color_ptr + 1
    rts
