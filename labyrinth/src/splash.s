; ---------------------------------------------------------------------------
; Splash screen
; ---------------------------------------------------------------------------

; Present a classic C64 title card before the first game. The machine's
; uppercase/graphics character set is intentional: it gives the splash the
; familiar look of commercial C64 loaders and title screens.
show_splash:
    lda #COLOR_BLUE
    sta BORDER_COLOR
    sta BACKGROUND
    lda #147
    jsr CHROUT
    jsr draw_splash_box

    draw_text_at splash_title_text, 5, 6, COLOR_YELLOW
    draw_text_at splash_language_text, 3, 9, COLOR_LIGHT_BLUE
    draw_text_at splash_rules_text, 3, 12, COLOR_LIGHT_GREEN     ; 34 characters, exactly the box interior
    draw_text_at splash_author_text, 11, 15, COLOR_WHITE
    draw_text_at splash_prompt_text, 4, 18, COLOR_YELLOW

    ; Ignore a key used to RUN the PRG, then wait for a fresh key press.
    jsr flush_keyboard
splash_wait_for_key:
    jsr GETIN
    beq splash_wait_for_key
    rts

draw_splash_box:
    lda #2
    ldy #3
    jsr point_to_xy
    jsr draw_splash_horizontal

    lda #2
    ldy #20
    jsr point_to_xy
    jsr draw_splash_horizontal

    lda #4
    sta rows_left
draw_splash_sides:
    lda #2
    ldy rows_left
    jsr point_to_xy
    ldy #0
    lda #CHAR_WALL
    sta (screen_ptr),y
    lda #COLOR_LIGHT_BLUE
    sta (color_ptr),y

    lda #37
    ldy rows_left
    jsr point_to_xy
    ldy #0
    lda #CHAR_WALL
    sta (screen_ptr),y
    lda #COLOR_LIGHT_BLUE
    sta (color_ptr),y

    inc rows_left
    lda rows_left
    cmp #20
    bne draw_splash_sides
    rts

draw_splash_horizontal:
    ldy #0
draw_splash_horizontal_cell:
    lda #CHAR_WALL
    sta (screen_ptr),y
    lda #COLOR_LIGHT_BLUE
    sta (color_ptr),y
    iny
    cpy #36
    bne draw_splash_horizontal_cell
    rts
