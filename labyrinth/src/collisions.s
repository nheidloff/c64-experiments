; ---------------------------------------------------------------------------
; Collisions
; ---------------------------------------------------------------------------

; Tested in software against the cached pixel coordinates. The VIC-II collision
; register cannot say which of six sprites touched which, and a false positive
; there would cost the player a life.
check_collisions:
    lda ent_alive + ENT_BULLET
    beq @hero_checks
    ldx #ENT_MONSTER_A
    jsr try_bullet_hit
    ldx #ENT_MONSTER_B
    jsr try_bullet_hit

@hero_checks:
    ldx #ENT_MONSTER_A
    jsr try_hero_hit
    ldx #ENT_MONSTER_B
    jsr try_hero_hit

    ; The gold is a cell, not a sprite overlap: the hero has to arrive on it.
    lda gold_taken
    bne @done
    lda ent_off + ENT_HERO
    bne @done
    lda ent_cell_x + ENT_HERO
    cmp #GOLD_CELL_X
    bne @done
    lda ent_cell_y + ENT_HERO
    cmp #GOLD_CELL_Y
    bne @done
    lda #1
    sta level_won
@done:
    rts

; X = monster index. Resolved before the hero test, so a simultaneous hit
; favours the player.
try_bullet_hit:
    lda ent_alive,x
    beq @done
    lda ent_alive + ENT_BULLET
    beq @done
    ldy #ENT_BULLET
    jsr entities_overlap
    bcc @done
    lda #0
    sta ent_alive,x             ; gone until the hero loses a life
    sta ent_alive + ENT_BULLET
@done:
    rts

; X = monster index.
try_hero_hit:
    lda ent_alive,x
    beq @done
    ldy #ENT_HERO
    jsr entities_overlap
    bcc @done
    lda #1
    sta hero_hit
@done:
    rts

; X and Y are entity indices. Carry set when the two visibly overlap. The X
; difference is 16-bit, so its high byte must be $00 or $ff before the low byte
; is worth testing.
entities_overlap:
    lda ent_px_lo,x
    sec
    sbc ent_px_lo,y
    sta tmp1
    lda ent_px_hi,x
    sbc ent_px_hi,y
    beq @dx_positive
    cmp #$ff
    bne @no
    lda tmp1
    cmp #HIT_NEG
    bcc @no
    jmp @dy
@dx_positive:
    lda tmp1
    cmp #HIT_DISTANCE
    bcs @no

@dy:
    lda ent_py,x
    sec
    sbc ent_py,y
    bcc @dy_negative
    cmp #HIT_DISTANCE
    bcs @no
    sec
    rts
@dy_negative:
    cmp #HIT_NEG
    bcc @no
    sec
    rts
@no:
    clc
    rts
