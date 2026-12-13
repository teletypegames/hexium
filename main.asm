; Hexium - a hexagonal infection board game for the Commodore 64
;
; Build: acme -f cbm -o hexium.prg main.asm
; Self-test: -DAUTOPLAY=1 plays the games of boards/selftest.asm computer
; against computer and checks that each ends as tools/hexgen says.
; Screen test: -DTESTKEYS=1 -I <folder> presses the keys of <folder>/testkeys.asm
; (!text "2", 0) about a second apart; a space stands for the fire button.

!source "lib/acmelib/core/c64/hw.asm"
!source "defs.asm"

* = $0801
        !word basic_end, 10
        !byte $9e
        !text "2064"
        !byte 0
basic_end
        !word 0

* = $0810
start
        sei
        cld
        jsr screen_init
        jsr sound_init
        jsr irq_init
!ifdef AUTOPLAY {
        lda #0
        sta music_on
        jmp selftest
}
        jmp title

!source "lib/acmelib/core/c64/irq.asm"
!source "lib/acmelib/core/c64/input.asm"
!source "sound.asm"
!source "screen.asm"
!source "rules.asm"
!source "ai.asm"
!source "draw.asm"
!source "game.asm"
!source "menu.asm"
!source "vars.asm"
!if * > CHARSET { !error "the program runs into the character set" }

* = CHARSET
!source "gfx/charset.asm"

* = SPRITES
!source "gfx/cursor.asm"
!if cursor0 != SPRITES { !error "the cursor must start the sprite area" }

* = DATA
!source "text.asm"
!source "boards/boards.asm"
!ifdef AUTOPLAY {
!source "boards/selftest.asm"
!if TEST_COUNT > MAX_TESTS { !error "too many self-test games" }
}
!if * > BUF { !error "the program runs into the buffers" }
