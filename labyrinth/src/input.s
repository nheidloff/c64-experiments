; ---------------------------------------------------------------------------
; Input
; ---------------------------------------------------------------------------

; Drain the keyboard buffer. Direction is latched rather than applied per step,
; so the last arrow seen this frame wins and the KERNAL's repeat delay does not
; matter. SPACE fires immediately.
read_input:
    jsr GETIN
    bne @decode
    rts

@decode:
    cmp #KEY_UP
    beq @up
    cmp #'W'
    beq @up
    cmp #'w'
    beq @up

    cmp #KEY_DOWN
    beq @down
    cmp #'S'
    beq @down
    cmp #'s'
    beq @down

    cmp #KEY_LEFT
    beq @left
    cmp #'A'
    beq @left
    cmp #'a'
    beq @left

    cmp #KEY_RIGHT
    beq @right
    cmp #'D'
    beq @right
    cmp #'d'
    beq @right

    cmp #KEY_FIRE
    beq @fire
    jmp read_input

@up:
    lda #DIR_UP
    bne @latch
@down:
    lda #DIR_DOWN
    bne @latch
@left:
    lda #DIR_LEFT
    bne @latch
@right:
    lda #DIR_RIGHT
@latch:
    sta wanted_dir
    jmp read_input

@fire:
    jsr fire_bullet
    jmp read_input

; One bullet at a time, launched along the direction the hero last travelled.
fire_bullet:
    lda ent_alive + ENT_BULLET
    bne @done
    lda hero_facing
    beq @done
    sta ent_dir + ENT_BULLET
    lda ent_cell_x + ENT_HERO
    sta ent_cell_x + ENT_BULLET
    lda ent_cell_y + ENT_HERO
    sta ent_cell_y + ENT_BULLET
    lda #0
    sta ent_off + ENT_BULLET
    lda #1
    sta ent_alive + ENT_BULLET
@done:
    rts
