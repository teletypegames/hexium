; Hexium - the rules: the board, move lists, making and taking back a move
;
; The grid is 13x13 with axial coordinates; a cell's six neighbours are at
; +-1, +-13, -12 and +12, the twelve cells two steps away at the offsets of
; R2 below. Every playable cell has two cells of wall around it, so these
; offsets never leave the grid and BOARD+offset,x reads them directly.
; tools/hexgen has the same rules in Go, in the same order.

N1_0 = 1
N1_1 = -1
N1_2 = GRID_W
N1_3 = -GRID_W
N1_4 = 1 - GRID_W
N1_5 = GRID_W - 1
R2_0 = 2
R2_1 = -2
R2_2 = 2 * GRID_W
R2_3 = -2 * GRID_W
R2_4 = 2 - 2 * GRID_W
R2_5 = 2 * GRID_W - 2
R2_6 = GRID_W + 1
R2_7 = -GRID_W - 1
R2_8 = 2 - GRID_W
R2_9 = GRID_W - 2
R2_10 = 1 - 2 * GRID_W
R2_11 = 2 * GRID_W - 1

B_NAME      = 0                         ; a board record: name, opponent, column and row of cell (0,0), 81 cells
B_OPP       = NAME_LEN
B_X0        = NAME_LEN + 1
B_Y0        = NAME_LEN + 2
B_CELLS     = NAME_LEN + 3

; load_board: board A into BOARD, CELLS and the screen tables
load_board
        sta board_no
        tax
        lda board_lo,x
        sta ptr4
        lda board_hi,x
        sta ptr4+1
        ldy #NAME_LEN-1
-       lda (ptr4),y
        sta board_name,y
        dey
        bpl -
        lda #0
        sta board_name+NAME_LEN
        ldy #B_OPP
        lda (ptr4),y
        sta board_opp
        iny
        lda (ptr4),y
        sta board_x0
        iny
        lda (ptr4),y
        sta board_y0
        ldx #0
        lda #WALL
-       sta BOARD,x
        inx
        bne -
        lda #0
        sta cnt+SIDE_A
        sta cnt+SIDE_B
        lda #B_CELLS
        sta tmp1                        ; the record's cell
        lda #2 * GRID_W + 2
        sta tmp2                        ; the grid cell
        lda #0
        sta tmp3                        ; r
lb_row  lda #0
        sta tmp4                        ; q
lb_cell ldy tmp1
        lda (ptr4),y
        beq lb_next
        ldx tmp2
        sec
        sbc #1
        sta BOARD,x
        beq +
        tay
        lda cnt,y
        clc
        adc #1
        sta cnt,y
+       lda tmp4                        ; column = x0 + 2q + r
        asl
        adc tmp3
        adc board_x0
        sta IDX_COL,x
        lda tmp3                        ; row = y0 + 2r
        asl
        adc board_y0
        sta IDX_ROW,x
lb_next inc tmp1
        inc tmp2
        inc tmp4
        lda tmp4
        cmp #SIDE
        bne lb_cell
        lda tmp2
        clc
        adc #GRID_W - SIDE
        sta tmp2
        inc tmp3
        lda tmp3
        cmp #SIDE
        bne lb_row
        ldx #0                          ; the playable cells, ascending
        ldy #0
-       lda BOARD,x
        cmp #WALL
        beq +
        txa
        sta CELLS,y
        iny
+       inx
        cpx #GRID_W * GRID_W
        bne -
        sty ncells
        rts

; empties: A = the empty cells
empties
        lda ncells
        sec
        sbc cnt+SIDE_A
        sec
        sbc cnt+SIDE_B
        rts

; set_lists: mt, mf = the move lists of ply X
set_lists
        lda #0
        sta mt
        sta mf
        txa
        clc
        adc #>MV_TO
        sta mt+1
        txa
        clc
        adc #>MV_FROM
        sta mf+1
        rts

!macro clone_try .off {
        cmp BOARD + .off,x
        beq gen_add_clone
}
!macro jump_try .off {
        lda BOARD + .off,x
        cmp g_side
        bne +
        cpy #MAX_MOVES                  ; a full list takes no more moves
        bcs +
        txa
        sta (mt),y
        clc
        adc #(.off) & $ff
        sta (mf),y
        iny
+
}

; gen: side g_side's moves into the lists at mt, mf: every clone, then every jump; Y = A = g_n = their number
gen
        ldy #0
        ldx #0
gen_c   cpx ncells
        bne +
        jmp gen_j
+       stx g_pos
        lda CELLS,x
        tax
        lda BOARD,x
        bne gen_cn
        lda g_side
        +clone_try N1_0
        +clone_try N1_1
        +clone_try N1_2
        +clone_try N1_3
        +clone_try N1_4
        +clone_try N1_5
gen_cn  ldx g_pos
        inx
        jmp gen_c
gen_add_clone
        cpy #MAX_MOVES
        bcs gen_cn
        txa
        sta (mt),y
        lda #CLONE
        sta (mf),y
        iny
        jmp gen_cn
gen_j   ldx #0
gen_jl  cpx ncells
        bne +
        jmp gen_full
+
        stx g_pos
        lda CELLS,x
        tax
        lda BOARD,x
        beq +
        jmp gen_jn
+       +jump_try R2_0
        +jump_try R2_1
        +jump_try R2_2
        +jump_try R2_3
        +jump_try R2_4
        +jump_try R2_5
        +jump_try R2_6
        +jump_try R2_7
        +jump_try R2_8
        +jump_try R2_9
        +jump_try R2_10
        +jump_try R2_11
gen_jn  ldx g_pos
        inx
        jmp gen_jl
gen_full
        sty g_n
        tya
        rts

!macro flip_try .off {
        lda BOARD + .off,x
        cmp m_opp
        bne +
        lda m_side
        sta BOARD + .off,x
        txa
        clc
        adc #(.off) & $ff
        sta FLIPS,y
        iny
+
}

; set_side: m_side = A, m_opp = the other side
set_side
        sta m_side
        eor #3
        sta m_opp
        rts

; play: makes m_to / m_from for m_side; the turned cells go on FLIPS from m_f0 = fsp
play
        ldx m_to
        lda m_side
        sta BOARD,x
        lda m_from
        cmp #CLONE
        bne +
        ldy m_side
        lda cnt,y
        clc
        adc #1
        sta cnt,y
        jmp ++
+       tax
        lda #EMPTY
        sta BOARD,x
        ldx m_to
++      ldy fsp
        sty m_f0
        +flip_try N1_0
        +flip_try N1_1
        +flip_try N1_2
        +flip_try N1_3
        +flip_try N1_4
        +flip_try N1_5
        sty fsp
        tya
        sec
        sbc m_f0
        sta m_nf
        ldy m_side
        clc
        adc cnt,y
        sta cnt,y
        ldy m_opp
        lda cnt,y
        sec
        sbc m_nf
        sta cnt,y
        rts

; undo: takes back m_to / m_from of m_side, whose turned cells start at FLIPS m_f0
undo
        ldy m_f0
-       cpy fsp
        beq +
        ldx FLIPS,y
        lda m_opp
        sta BOARD,x
        iny
        bne -
+       lda fsp
        sec
        sbc m_f0
        sta m_nf
        ldy m_side
        lda cnt,y
        sec
        sbc m_nf
        sta cnt,y
        ldy m_opp
        lda cnt,y
        clc
        adc m_nf
        sta cnt,y
        lda m_f0
        sta fsp
        ldx m_to
        lda #EMPTY
        sta BOARD,x
        lda m_from
        cmp #CLONE
        bne +
        ldy m_side
        lda cnt,y
        sec
        sbc #1
        sta cnt,y
        rts
+       tax
        lda m_side
        sta BOARD,x
        rts

; is_clone / is_jump: Z set when cell A is a neighbour / two steps from cell X (A, X kept)
is_clone
        sta tmp5
        stx tmp6
        sec
        sbc tmp6
        ldx #5
-       cmp n1_offsets,x
        beq +
        dex
        bpl -
+       php
        ldx tmp6
        lda tmp5
        plp
        rts
is_jump
        sta tmp5
        stx tmp6
        sec
        sbc tmp6
        ldx #11
-       cmp r2_offsets,x
        beq +
        dex
        bpl -
+       php
        ldx tmp6
        lda tmp5
        plp
        rts

n1_offsets  !byte N1_0 & $ff, N1_1 & $ff, N1_2 & $ff, N1_3 & $ff, N1_4 & $ff, N1_5 & $ff
r2_offsets  !byte R2_0 & $ff, R2_1 & $ff, R2_2 & $ff, R2_3 & $ff, R2_4 & $ff, R2_5 & $ff
            !byte R2_6 & $ff, R2_7 & $ff, R2_8 & $ff, R2_9 & $ff, R2_10 & $ff, R2_11 & $ff
