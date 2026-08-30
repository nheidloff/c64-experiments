; ---------------------------------------------------------------------------
; Monster behaviour
; ---------------------------------------------------------------------------

; X = monster index. Called only on a cell boundary. The monster prefers the
; direction that closes the larger gap to the hero, never reverses unless it is
; in a dead end, and every fourth frame or so ignores the chase entirely so the
; two do not trace identical paths.
choose_monster_dir:
    jsr build_legal_mask
    ldy ent_dir,x
    beq @options
    lda dir_opposite,y
    tay
    lda dir_bit,y
    eor #$ff
    and legal_mask
    beq @options                ; dead end: reversing is the only way out
    sta legal_mask
@options:
    lda legal_mask
    bne @choose
    lda #DIR_NONE               ; walled in on all four sides
    sta ent_dir,x
    rts
@choose:
    lda rnd
    and #%00000011
    beq @random
    jsr chase_pick
    bne @store
@random:
    jsr random_pick
@store:
    sta ent_dir,x
    rts

; X = entity index. legal_mask gets one bit per open neighbour.
build_legal_mask:
    lda #0
    sta legal_mask
    ldy #DIR_UP
@loop:
    sty temp_dir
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
    ldy temp_dir
    bcc @next
    lda legal_mask
    ora dir_bit,y
    sta legal_mask
@next:
    iny
    cpy #DIR_RIGHT + 1
    bne @loop
    rts

; X = monster index. Returns a legal direction towards the hero, or 0.
chase_pick:
    lda #DIR_NONE
    sta chase_h
    sta chase_v

    lda ent_cell_x + ENT_HERO
    sec
    sbc ent_cell_x,x
    beq @no_h
    bcs @hero_right
    eor #$ff                    ; hero is to the left: negate the difference
    clc
    adc #1
    sta h_dist
    lda #DIR_LEFT
    sta chase_h
    jmp @vertical
@hero_right:
    sta h_dist
    lda #DIR_RIGHT
    sta chase_h
    jmp @vertical
@no_h:
    sta h_dist

@vertical:
    lda ent_cell_y + ENT_HERO
    sec
    sbc ent_cell_y,x
    beq @no_v
    bcs @hero_below
    eor #$ff
    clc
    adc #1
    sta v_dist
    lda #DIR_UP
    sta chase_v
    jmp @decide
@hero_below:
    sta v_dist
    lda #DIR_DOWN
    sta chase_v
    jmp @decide
@no_v:
    sta v_dist

@decide:
    lda h_dist
    cmp v_dist
    bcc @vertical_first
    lda chase_h
    jsr dir_if_legal
    bne @done
    lda chase_v
    jmp dir_if_legal
@vertical_first:
    lda chase_v
    jsr dir_if_legal
    bne @done
    lda chase_h
    jmp dir_if_legal
@done:
    rts

; A = candidate direction. Returns it when legal, otherwise 0. Z reflects the
; result, so callers can branch on "no direction".
dir_if_legal:
    tay
    beq @none
    lda dir_bit,y
    and legal_mask
    beq @none
    tya
    rts
@none:
    lda #0
    rts

; Returns a direction picked from legal_mask, scanning from a random start.
; legal_mask is known to be non-zero, so the scan always terminates.
random_pick:
    lda rnd
    lsr
    lsr
    and #%00000011
    clc
    adc #DIR_UP
    tay
@scan:
    lda dir_bit,y
    and legal_mask
    bne @found
    iny
    cpy #DIR_RIGHT + 1
    bcc @scan
    ldy #DIR_UP
    jmp @scan
@found:
    tya
    rts
