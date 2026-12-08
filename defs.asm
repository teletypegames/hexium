; Hexium - constants, memory map and zero page

; memory map (VIC bank 0)
SCREEN      = $0400
SPRPTR      = SCREEN + $3f8
COLRAM      = $d800
CHARSET     = $3000
SPRITES     = $3800
DATA        = $3840
COLOFF      = $d4                       ; (>COLRAM) - (>SCREEN)
!if COLOFF != (((>COLRAM) - (>SCREEN)) & $ff) { !error "COLOFF does not match the screen and colour RAM" }
MEM_GAME    = $1c                       ; screen $0400, characters $3000
!if MEM_GAME != (((SCREEN / $0400) << 4) | ((CHARSET / $0800) << 1)) { !error "MEM_GAME does not match" }
CURSOR_PTR  = SPRITES / 64

; buffers outside the program file
BUF         = $c000
BOARD       = BUF                       ; 169 cells of the 13x13 grid: EMPTY, SIDE_A, SIDE_B or WALL
CELLS       = BUF + $100                ; the playable cells in ascending order
MV_TO       = BUF + $200                ; move lists, a page for each ply of the search
MV_FROM     = BUF + $600
MAX_PLY     = 4
FLIPS       = BUF + $a00                ; the cells turned by the moves made, a stack
IDX_COL     = BUF + $b00                ; screen column and row of each grid cell
IDX_ROW     = BUF + $c00
!if IDX_ROW + $100 > $d000 { !error "the buffers run into the I/O area" }

; the grid: axial coordinates (q, r), playable q, r = 2..10
GRID_W      = 13
SIDE        = 9
EMPTY       = 0
SIDE_A      = 1
SIDE_B      = 2
WALL        = 3
CLONE       = $ff                       ; the from of a clone move
MAX_MOVES   = 250
MAX_PLIES   = 200                       ; a game stops after this many moves
NAME_LEN    = 16
GROUP       = 5                         ; boards a password covers

; scores: offset binary, 128 = even
SCORE_MIN   = 1                         ; -127
SCORE_MAX   = 255                       ; +127

; VIC-II
VIC_SPRX    = $d000
VIC_SPRY    = $d001
VIC_SPRXHI  = $d010
VIC_CR1     = $d011
VIC_RASTER  = $d012
VIC_SPREN   = $d015
VIC_CR2     = $d016
VIC_SPRDH   = $d017
VIC_MEM     = $d018
VIC_IRQ     = $d019
VIC_IRQEN   = $d01a
VIC_SPRPRI  = $d01b
VIC_SPRMC   = $d01c
VIC_SPRDW   = $d01d
VIC_BORDER  = $d020
VIC_BG      = $d021
VIC_SPRCOL  = $d027
CR1_ON      = $1b
CR2_HIRES   = $08

; CIA
CIA1_PRA    = $dc00
CIA1_PRB    = $dc01
CIA1_ICR    = $dc0d
CIA2_ICR    = $dd0d

; SID
SID         = $d400
SID_V1      = SID
SID_V2      = SID + 7
SID_V3      = SID + 14
SID_VOL     = SID + 24

; KERNAL
IRQVEC      = $0314
SCNKEY      = $ff9f
GETIN       = $ffe4
IRQ_EXIT    = $ea81

RASTER_BOT  = 250

; colours
BLACK = 0
WHITE = 1
RED = 2
CYAN = 3
PURPLE = 4
GREEN = 5
BLUE = 6
YELLOW = 7
ORANGE = 8
BROWN = 9
LRED = 10
DGREY = 11
GREY = 12
LGREEN = 13
LBLUE = 14
LGREY = 15

COL_A       = LRED
COL_B       = CYAN
COL_EMPTY   = DGREY
COL_CLONE   = LGREEN
COL_JUMP    = YELLOW
COL_SELECT  = WHITE

; screen codes of the character set
CH_SPACE    = 32
CH_ZERO     = 48
CH_DOT      = 46
CH_EMPTY    = 64                        ; a cell is 2x2 characters: top left, top right, bottom left, bottom right
CH_FULL     = 68
CH_MID      = 72
CH_THIN     = 76
CH_FTL      = 80
CH_FT       = 81
CH_FTR      = 82
CH_FL       = 83
CH_FR       = 84
CH_FBL      = 85
CH_FB       = 86
CH_FBR      = 87
CH_MARK     = 88
CH_LOGO     = 128

; the screen
PANEL_X     = 29
LOGO_X      = 8
LOGO_Y      = 3

; zero page
ptr1        = $fb
ptr2        = $fd
ptr3        = $22
ptr4        = $24
tmp1        = $26
tmp2        = $27
tmp3        = $28
tmp4        = $29
tmp5        = $2a
tmp6        = $2b
mt          = $2c                       ; the move lists of the current ply
mf          = $2e
