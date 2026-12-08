; Hexium - drawing the board, the panel and the cursor
;
; A cell is 2x2 characters at screen column board_x0 + 2q + r, row
; board_y0 + 2r (IDX_COL / IDX_ROW), so the rows interlock like bricks.

; draw_board: every playable cell
draw_board
        ldx #0
-       cpx ncells
        beq +
        stx tmp4
        lda CELLS,x
        tax
        jsr draw_cell
        ldx tmp4
        inx
        bne -
+       rts

; draw_cell: grid cell X as it stands (X kept)
draw_cell
        ldy BOARD,x
        lda side_col,y
        sta dc_col
        lda side_char,y
; draw_cell_as: grid cell X as the four characters from A, in colour dc_col (X kept)
draw_cell_as
        sta dc_char
        stx dc_cell
        ldy IDX_ROW,x
        lda IDX_COL,x
        tax
        jsr set_pos
        ldy #0
        lda dc_char
        sta (ptr1),y
        iny
        clc
        adc #1
        sta (ptr1),y
        ldy #40
        adc #1
        sta (ptr1),y
        iny
        adc #1
        sta (ptr1),y
        lda dc_col
        ldy #0
        sta (ptr2),y
        iny
        sta (ptr2),y
        ldy #40
        sta (ptr2),y
        iny
        sta (ptr2),y
        ldx dc_cell
        rts

side_col    !byte COL_EMPTY, COL_A, COL_B
side_char   !byte CH_EMPTY, CH_FULL, CH_FULL

; draw_piece_icon: a piece of side A at column X, row Y
draw_piece_icon
        sta tmp1
        jsr set_pos
        ldy tmp1
        lda side_col,y
        sta tmp1
        ldy #0
        lda #CH_FULL
        sta (ptr1),y
        iny
        lda #CH_FULL+1
        sta (ptr1),y
        ldy #40
        lda #CH_FULL+2
        sta (ptr1),y
        iny
        lda #CH_FULL+3
        sta (ptr1),y
        lda tmp1
        ldy #0
        sta (ptr2),y
        iny
        sta (ptr2),y
        ldy #40
        sta (ptr2),y
        iny
        sta (ptr2),y
        rts

PANEL_A_ROW = 5
PANEL_B_ROW = 12

; draw_panel: the frame, the two sides' pieces and names
draw_panel
        lda #DGREY
        sta text_col
        lda #8
        sta frame_w
        lda #17
        sta frame_h
        ldx #PANEL_X
        ldy #3
        jsr draw_frame
        lda #SIDE_A
        ldx #PANEL_X+2
        ldy #PANEL_A_ROW
        jsr draw_piece_icon
        lda #SIDE_B
        ldx #PANEL_X+2
        ldy #PANEL_B_ROW
        jsr draw_piece_icon
        lda #COL_A
        sta text_col
        lda name_a
        ldx name_a+1
        jsr set_text
        ldx #PANEL_X+2
        ldy #PANEL_A_ROW+3
        jsr print
        lda #COL_B
        sta text_col
        lda name_b
        ldx name_b+1
        jsr set_text
        ldx #PANEL_X+2
        ldy #PANEL_B_ROW+3
        jsr print
        lda #WHITE                      ; the board's name over the board
        sta text_col
        lda #<board_name
        ldx #>board_name
        jsr set_text
        ldx #2
        ldy #1
        jmp print

; draw_counts: the pieces of both sides and the turn marker
draw_counts
        lda #WHITE
        sta text_col
        lda cnt+SIDE_A
        ldx #PANEL_X+5
        ldy #PANEL_A_ROW+1
        jsr print_num2
        lda cnt+SIDE_B
        ldx #PANEL_X+5
        ldy #PANEL_B_ROW+1
        jsr print_num2
        lda #CH_SPACE
        ldx turn
        cpx #SIDE_A
        bne +
        lda #CH_MARK
+       ldx #PANEL_X+1
        ldy #PANEL_A_ROW+3
        jsr put_char
        lda #CH_SPACE
        ldx turn
        cpx #SIDE_B
        bne +
        lda #CH_MARK
+       ldx #PANEL_X+1
        ldy #PANEL_B_ROW+3
        jmp put_char

; cursor_show: the cursor sprite over grid cell X, in colour A
cursor_show
        sta VIC_SPRCOL
        lda IDX_COL,x
        asl
        asl
        asl
        clc
        adc #24 - 1
        sta VIC_SPRX
        lda IDX_ROW,x
        asl
        asl
        asl
        clc
        adc #50 - 1
        sta VIC_SPRY
        lda #1
        sta VIC_SPREN
        rts

cursor_hide
        lda #0
        sta VIC_SPREN
        rts

; hint: text A (low), X (high) on the bottom row, centred, in grey
hint
        jsr set_text
        jsr clear_hint
        lda #GREY
        sta text_col
        ldy #24
        jmp print_centre
clear_hint
        ldx #39
        lda #CH_SPACE
-       sta SCREEN + 24 * 40,x
        dex
        bpl -
        rts
