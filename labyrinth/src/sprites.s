; ---------------------------------------------------------------------------
; Sprites
; ---------------------------------------------------------------------------

init_sprites:
    lda #<(hero_sprite / 64)
    sta SPRITE_POINTERS + ENT_HERO
    lda #<(monster_a_sprite / 64)
    sta SPRITE_POINTERS + ENT_MONSTER_A
    lda #<(monster_b_sprite / 64)
    sta SPRITE_POINTERS + ENT_MONSTER_B
    lda #<(bullet_sprite / 64)
    sta SPRITE_POINTERS + ENT_BULLET
    ; Lower-numbered VIC-II sprites win overlap priority, so the bright
    ; highlight sits in front of the orange base.
    lda #<(gold_highlight_sprite / 64)
    sta SPRITE_POINTERS + SPRITE_GOLD_HIGHLIGHT
    lda #<(gold_sprite / 64)
    sta SPRITE_POINTERS + SPRITE_GOLD_BASE

    lda #COLOR_LIGHT_RED
    sta SPRITE_COLOR_BASE + ENT_HERO
    lda #COLOR_LIGHT_GREEN
    sta SPRITE_COLOR_BASE + ENT_MONSTER_A
    lda #COLOR_CYAN
    sta SPRITE_COLOR_BASE + ENT_MONSTER_B
    lda #COLOR_WHITE
    sta SPRITE_COLOR_BASE + ENT_BULLET
    lda #COLOR_YELLOW
    sta SPRITE_COLOR_BASE + SPRITE_GOLD_HIGHLIGHT
    lda #COLOR_ORANGE
    sta SPRITE_COLOR_BASE + SPRITE_GOLD_BASE

    ; The gold never moves, so place it once here.
    lda #<GOLD_SPRITE_X
    sta SPRITE_X_BASE + SPRITE_GOLD_HIGHLIGHT * 2
    sta SPRITE_X_BASE + SPRITE_GOLD_BASE * 2
    lda #GOLD_SPRITE_Y
    sta SPRITE_X_BASE + SPRITE_GOLD_HIGHLIGHT * 2 + 1
    sta SPRITE_X_BASE + SPRITE_GOLD_BASE * 2 + 1

    ; Put the gold behind character graphics so the maze walls mask the pile;
    ; the moving entities stay in front. All artwork is normal resolution.
    lda #GOLD_SPRITE_MASK
    sta SPRITE_PRIORITY
    lda #0
    sta SPRITE_X_EXPAND
    sta SPRITE_Y_EXPAND
    sta SPRITE_MULTICOLOR
    rts

; Convert every live entity's cell and offset into VIC-II pixel coordinates,
; cache them for the collision tests, and rebuild the MSB and enable masks.
update_sprites:
    lda #0
    sta sprite_msb
    sta sprite_enable
    ldx #0
@loop:
    lda ent_alive,x
    beq @next

    ldy ent_cell_x,x
    lda cell_px_lo,y
    sta tmp1
    lda cell_px_hi,y
    sta tmp2
    ldy ent_cell_y,x
    lda cell_py,y
    sta tmp3

    ; The offset applies to whichever axis the entity is travelling along.
    lda ent_dir,x
    cmp #DIR_LEFT
    bcs @horizontal
    lda tmp3
    clc
    adc ent_off,x
    sta tmp3
    jmp @place
@horizontal:
    lda tmp1
    clc
    adc ent_off,x
    sta tmp1
    bcc @place
    inc tmp2

@place:
    lda tmp1
    sta ent_px_lo,x
    lda tmp2
    sta ent_px_hi,x
    lda tmp3
    sta ent_py,x

    txa
    asl
    tay
    lda tmp1
    sta SPRITE_X_BASE,y
    lda tmp3
    sta SPRITE_X_BASE + 1,y

    lda tmp2
    beq @enable
    lda sprite_msb
    ora sprite_bit,x
    sta sprite_msb
@enable:
    lda sprite_enable
    ora sprite_bit,x
    sta sprite_enable

@next:
    inx
    cpx #ENT_COUNT
    bne @loop

    lda gold_taken
    bne @commit
    lda sprite_enable
    ora #GOLD_SPRITE_MASK
    sta sprite_enable
    lda sprite_msb
    ora #GOLD_SPRITE_MASK       ; the gold sits beyond X=255
    sta sprite_msb
@commit:
    lda sprite_msb
    sta SPRITE_X_MSB
    lda sprite_enable
    sta SPRITE_ENABLE
    rts
