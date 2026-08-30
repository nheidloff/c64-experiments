.setcpu "6502"

.ifndef PRG_PAYLOAD_SIZE
    .error "PRG_PAYLOAD_SIZE is required"
.endif

.ifndef PRG_END
    .error "PRG_END is required"
.endif

.segment "CART"

; Standard CBM80 cartridge header. The KERNAL calls cold_start after reset.
.word cold_start
.word cold_start
.byte $c3, $c2, $cd, $38, $30

cold_start:
    sei
    cld
    ldx #$ff
    txs

    ; Complete the normal KERNAL hardware, RAM, vector, and VIC setup.
    jsr $fda3
    jsr $fd50
    jsr $fd15
    jsr $ff5b
    sei

    ; Bank switching replaces ROM at $8000, so run the copier from RAM.
    ldx #(ram_loader_end - ram_loader - 1)
copy_loader:
    lda ram_loader,x
    sta $0200,x
    dex
    bpl copy_loader
    jmp $0200

ram_loader:
    lda #$01
    sta $fb
    lda #$08
    sta $fc
    lda #<PRG_PAYLOAD_SIZE
    sta $fd
    lda #>PRG_PAYLOAD_SIZE
    sta $fe
    lda #$01
    sta $de00
    ldy #$00

copy_byte:
source:
    lda $8000,y
    sta ($fb),y

    sec
    lda $fd
    sbc #$01
    sta $fd
    lda $fe
    sbc #$00
    sta $fe
    ora $fd
    beq copy_done

    iny
    bne copy_byte
    inc $fc
    inc $0200 + (source + 2 - ram_loader)
    lda $0200 + (source + 2 - ram_loader)
    cmp #$a0
    bne copy_byte

    inc $de00
    lda #$80
    sta $0200 + (source + 2 - ram_loader)
    bne copy_byte

copy_done:
    ; Reveal the copied RAM, update BASIC's end pointer, and enter the game.
    lda #$80
    sta $de00
    lda #<PRG_END
    sta $2d
    lda #>PRG_END
    sta $2e
    jmp $080d

ram_loader_end:
