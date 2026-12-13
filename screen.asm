; Hexium - screen helpers

; screen_init: the game's video setup
screen_init
        lda #BLACK
        sta VIC_BORDER
        sta VIC_BG
        lda #MEM_GAME
        sta VIC_MEM
        lda #CR2_HIRES
        sta VIC_CR2
        lda #0
        sta VIC_SPRMC
        sta VIC_SPRDW
        sta VIC_SPRDH
        sta VIC_SPRPRI
        sta VIC_SPREN
        sta VIC_SPRXHI
        lda #CURSOR_PTR
        sta SPRPTR
        rts

!source "lib/acmelib/core/c64/screen/clear.asm"
!source "lib/acmelib/core/c64/screen/text.asm"
!source "lib/acmelib/core/c64/screen/centre.asm"
!source "lib/acmelib/core/c64/screen/num2.asm"
!source "lib/acmelib/core/c64/screen/frame.asm"
!source "lib/acmelib/core/c64/screen/set_text.asm"
!source "lib/acmelib/core/c64/screen/rows.asm"

; print_num4: the number A (low), X (high) as five digits at column 26, row Y, in text_col
print_num4
        sta pn_val
        stx pn_val+1
        sty pn_row
        lda #26
        sta pn_col
        ldx #0
--      ldy #CH_ZERO
-       lda pn_val
        sec
        sbc pn_lo,x
        sta tmp1
        lda pn_val+1
        sbc pn_hi,x
        bcc +
        sta pn_val+1
        lda tmp1
        sta pn_val
        iny
        bne -
+       stx pn_i
        tya
        ldx pn_col
        ldy pn_row
        jsr put_char
        inc pn_col
        ldx pn_i
        inx
        cpx #5
        bne --
        rts
pn_lo   !byte <10000, <1000, <100, <10, <1
pn_hi   !byte >10000, >1000, >100, >10, >1
