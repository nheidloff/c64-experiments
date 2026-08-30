; ---------------------------------------------------------------------------
; Shared macros
; ---------------------------------------------------------------------------

; Draw a zero-terminated string at a screen column/row in a given color.
; text_ptr, screen_ptr/color_ptr (via point_to_xy) and draw_color are clobbered.
.macro draw_text_at text, col, row, color
    lda #<text
    sta text_ptr
    lda #>text
    sta text_ptr + 1
    lda #col
    ldy #row
    jsr point_to_xy
    lda #color
    sta draw_color
    jsr draw_string
.endmacro

; Draw a zero-terminated string on the message row (see draw_message).
.macro draw_status_message text, color
    lda #<text
    sta text_ptr
    lda #>text
    sta text_ptr + 1
    lda #color
    sta draw_color
    jsr draw_message
.endmacro
