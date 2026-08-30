; ---------------------------------------------------------------------------
; Lives, winning and losing
; ---------------------------------------------------------------------------

hero_dies:
    lda #0
    sta ent_alive + ENT_BULLET
    jsr update_sprites

    ldx #6
@flash:
    lda #COLOR_LIGHT_RED
    sta BORDER_COLOR
    ldy #5
    jsr wait_frames
    lda #COLOR_BLUE
    sta BORDER_COLOR
    ldy #5
    jsr wait_frames
    dex
    bne @flash

    dec lives
    jsr draw_lives
    lda lives
    beq game_over

    jsr reset_actors
    jsr update_sprites
    ldy #30
    jsr wait_frames
    jsr flush_keyboard
    jmp game_loop

game_over:
    lda #0
    sta SPRITE_ENABLE
    lda #COLOR_LIGHT_RED
    sta BORDER_COLOR
    draw_status_message game_over_text, COLOR_LIGHT_RED
    jmp wait_for_restart

won_level:
    ; Keep the hero visible; clear the pile and everything still hunting them.
    lda #1
    sta gold_taken
    lda #0
    sta ent_alive + ENT_MONSTER_A
    sta ent_alive + ENT_MONSTER_B
    sta ent_alive + ENT_BULLET
    jsr update_sprites

    lda #COLOR_YELLOW
    sta BORDER_COLOR
    draw_status_message win_text, COLOR_YELLOW

wait_for_restart:
    jsr GETIN
    cmp #'R'
    beq restart_now
    cmp #'r'
    bne wait_for_restart
restart_now:
    jmp restart

; Return the hero and both monsters to their corners. Monsters shot during the
; previous life come back with the new one.
reset_actors:
    ldx #ENT_COUNT - 1
@clear:
    lda #DIR_NONE
    sta ent_dir,x
    lda #0
    sta ent_off,x
    sta ent_alive,x
    dex
    bpl @clear

    ldx #0
@spawn:
    lda actor_start_x,x
    sta ent_cell_x,x
    lda actor_start_y,x
    sta ent_cell_y,x
    lda actor_speed,x
    sta ent_speed,x
    lda #1
    sta ent_alive,x
    inx
    cpx #ACTOR_COUNT
    bne @spawn

    lda #SPEED_BULLET
    sta ent_speed + ENT_BULLET
    lda #DIR_NONE
    sta wanted_dir
    lda #DIR_RIGHT              ; so the hero can shoot before ever moving
    sta hero_facing
    lda #0
    sta hero_hit
    sta level_won
    rts
