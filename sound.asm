; Hexium - SID: sound effects on voice 3, a two-voice tune on voices 1 and 2
;
; sound_tick runs in the bottom interrupt: it slides the effect's pitch and
; ends it, and steps the tune every TUNE_STEP frames when music is on.

SFX_SELECT  = 0
SFX_CLONE   = 1
SFX_JUMP    = 2
SFX_BUZZ    = 3
SFX_WIN     = 4
SFX_LOSE    = 5
SFX_MOVE    = 6
SFX_FLIP    = 7
TUNE_STEP   = 10
TUNE_LENGTH = 32
GATE_OFF_AT = 6

!source "lib/acmelib/core/c64/sfx.asm"

;               select clone jump  buzz  win   lose  move  flip
sfx_wave  !byte $11,   $11,  $21,  $21,  $11,  $21,  $11,  $41
sfx_ad    !byte $05,   $08,  $09,  $0a,  $0a,  $0c,  $02,  $04
sfx_sr    !byte $00,   $00,  $00,  $00,  $00,  $00,  $00,  $00
sfx_freq  !byte $28,   $18,  $10,  $08,  $20,  $30,  $30,  $38
sfx_step  !byte $00,   $03,  $06,  $00,  $03,  $ff,  $00,  $fc
sfx_len   !byte 3,     8,    8,    12,   24,   40,   2,    5

!source "lib/acmelib/core/c64/sfx_freq.asm"
tune_lead !byte 29, 0, 27, 25, 24, 0, 22, 0, 25, 27, 29, 32, 29, 0, 0, 0, 30, 0, 29, 27, 25, 0, 24, 22, 24, 25, 27, 24, 22, 0, 0, 0
tune_bass !byte 10, 0, 10, 0, 6, 0, 6, 0, 1, 0, 1, 0, 8, 0, 8, 0, 3, 0, 3, 0, 10, 0, 10, 0, 5, 0, 5, 0, 10, 0, 0, 0
