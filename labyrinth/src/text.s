; ---------------------------------------------------------------------------
; Text and status
; ---------------------------------------------------------------------------

; Turn an X coordinate in A and a Y coordinate in Y into screen/color pointers.
point_to_xy:
    sta temp_x
    lda screen_row_lo,y
    clc
    adc temp_x
    sta screen_ptr
    lda screen_row_hi,y
    adc #0
    sta screen_ptr + 1
    lda screen_ptr
    sta color_ptr
    lda screen_ptr + 1
    clc
    adc #$d4
    sta color_ptr + 1
    rts

; text_ptr and draw_color must already be set.
draw_message:
    lda #MESSAGE_COL
    ldy #MESSAGE_ROW
    jsr point_to_xy
    jmp draw_string

draw_labels:
    draw_text_at title_text, TITLE_COL, 0, COLOR_YELLOW
    draw_text_at lives_text, LIVES_LABEL_COL, 0, COLOR_WHITE
    draw_text_at help_text, HELP_COL, 1, COLOR_WHITE

; One heart per remaining life. draw_string only maps A-Z, so the heart is a
; screen code written straight into screen RAM.
draw_lives:
    lda #LIVES_COL
    ldy #0
    jsr point_to_xy
    ldy #0
@loop:
    cpy lives
    bcs @spent
    lda #CHAR_HEART
    bne @store
@spent:
    lda #CHAR_SPACE
@store:
    sta (screen_ptr),y
    lda #COLOR_LIGHT_RED
    sta (color_ptr),y
    iny
    cpy #MAX_LIVES
    bne @loop
    rts

; Copy a zero-terminated ASCII label to screen RAM. Uppercase ASCII letters
; are converted to the C64's uppercase screen-code range.
draw_string:
    ldy #0
draw_string_loop:
    lda (text_ptr),y
    beq draw_string_done
    cmp #'A'
    bcc draw_string_store
    cmp #'Z' + 1
    bcs draw_string_store
    sec
    sbc #$40
draw_string_store:
    sta (screen_ptr),y
    lda draw_color
    sta (color_ptr),y
    iny
    bne draw_string_loop
draw_string_done:
    rts
