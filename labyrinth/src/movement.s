; ---------------------------------------------------------------------------
; Movement
; ---------------------------------------------------------------------------

move_entities:
    ldx #0
@loop:
    stx ent_index
    jsr move_entity
    ldx ent_index
    inx
    cpx #ENT_COUNT
    bne @loop
    rts

; X = entity index.
;
; ent_off counts pixels travelled into the cell named by ent_cell_x/ent_cell_y,
; always along the axis of ent_dir and always in 0..CELL_PIXELS-1. Moving up or
; left steps the cell backwards on the way out and restarts the offset at
; CELL_PIXELS, which keeps the arithmetic unsigned and makes "ent_off = 0" mean
; "exactly aligned" in every direction.
move_entity:
    lda ent_alive,x
    bne @active
    rts
@active:
    lda ent_off,x
    bne @travel                 ; mid-cell: committed to the current direction

    ; Aligned on a boundary, so a new direction may be chosen.
    cpx #ENT_HERO
    beq @hero
    cpx #ENT_BULLET
    beq @check_wall             ; a bullet flies straight until it is stopped
    jsr choose_monster_dir
    jmp @check_wall
@hero:
    jsr apply_hero_dir

@check_wall:
    lda ent_dir,x
    beq @done
    jsr neighbour_is_open
    bcs @travel
    cpx #ENT_BULLET
    beq @absorbed
    lda #DIR_NONE               ; walk into a wall and simply stop
    sta ent_dir,x
    rts
@absorbed:
    lda #0
    sta ent_alive,x
    rts

@travel:
    lda ent_dir,x
    beq @done
    cmp #DIR_LEFT
    beq @backward
    cmp #DIR_UP
    beq @backward

    ; Down or right: run the offset up to the far edge, then hand over.
    lda ent_off,x
    clc
    adc ent_speed,x
    cmp #CELL_PIXELS
    bcc @store
    jsr step_cell_by_dir
    lda #0
@store:
    sta ent_off,x
@done:
    rts

@backward:
    lda ent_off,x
    bne @subtract
    jsr step_cell_by_dir
    lda #CELL_PIXELS
    sta ent_off,x
@subtract:
    lda ent_off,x
    sec
    sbc ent_speed,x
    sta ent_off,x
    rts

; X = entity index. Moves the entity's cell one step along ent_dir.
step_cell_by_dir:
    ldy ent_dir,x
    lda ent_cell_x,x
    clc
    adc dir_dx,y
    sta ent_cell_x,x
    lda ent_cell_y,x
    clc
    adc dir_dy,y
    sta ent_cell_y,x
    rts

; X = entity index. Carry set when the cell adjacent along ent_dir is open.
neighbour_is_open:
    ldy ent_dir,x
    lda ent_cell_x,x
    clc
    adc dir_dx,y
    sta temp_x
    lda ent_cell_y,x
    clc
    adc dir_dy,y
    tay
    lda temp_x
    jmp cell_is_open

; A = cell x, Y = cell y. Carry set when the cell is a passage.
;
; Collision is answered from the logical grid rather than from screen RAM: one
; cell is nine characters now, and maze_data is never modified. The maze's solid
; border means no reachable cell is ever adjacent to an out-of-range index.
cell_is_open:
    sta temp_x
    lda maze_row_lo,y
    sta maze_ptr
    lda maze_row_hi,y
    sta maze_ptr + 1
    ldy temp_x
    lda (maze_ptr),y
    cmp #'#'
    beq @wall
    sec
    rts
@wall:
    clc
    rts

; X = ENT_HERO. Adopt the latched direction when it is not blocked; otherwise
; keep going the current way, leaving the request latched for the next junction.
apply_hero_dir:
    lda wanted_dir
    beq @done
    tay
    lda ent_cell_x,x
    clc
    adc dir_dx,y
    sta temp_x
    lda ent_cell_y,x
    clc
    adc dir_dy,y
    tay
    lda temp_x
    jsr cell_is_open
    bcc @done
    lda wanted_dir
    sta ent_dir,x
    sta hero_facing
@done:
    rts
