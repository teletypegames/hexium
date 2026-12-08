; Hexium - the computer opponent: alpha-beta search within a node budget
;
; Scores are offset binary (128 = even), so unsigned compares order them.
; search works on ply arrays: p_side, p_depth, p_alpha, p_beta for its own
; ply, p_n / p_i for the move list it walks and p_f0 for its move's flips.
; tools/hexgen/search.go is the same search; the self-test checks that both
; play the same games.

; rnd: the 16-bit xorshift; A = the next byte
rnd
        lda seed+1
        lsr
        lda seed
        ror
        eor seed+1
        sta seed+1
        ror
        eor seed
        sta seed
        eor seed+1
        sta seed+1
        rts

; neg: A = -A in offset binary
!macro neg {
        eor #$ff
        clc
        adc #1
}

; clamp: A between p_alpha and p_beta of ply X
clamp
        cmp p_alpha,x
        bcs +
        lda p_alpha,x
        rts
+       cmp p_beta,x
        bcc +
        lda p_beta,x
+       rts

; other_count: tmp2 = the pieces of the side that is not Y (Y kept)
other_count
        sty tmp1
        tya
        eor #3
        tay
        lda cnt,y
        sta tmp2
        ldy tmp1
        rts

; eval: A = the material of side Y against the other, offset binary (X, Y kept)
eval
        jsr other_count
        lda cnt,y
        sec
        sbc tmp2
        clc
        adc #128
        rts

; terminal: A = the score of side Y when it cannot move: the other side takes every empty cell (X kept)
terminal
        jsr other_count
        jsr empties
        clc
        adc tmp2
        sta tmp2                        ; the other side at the end
        lda cnt,y
        sec
        sbc tmp2
        beq +++
        bmi ++
        lsr
        lsr
        clc
        adc #128 + 100
        rts
++      eor #$ff                        ; -d
        clc
        adc #1
        lsr
        lsr
        sta tmp2
        lda #128 - 100
        sec
        sbc tmp2
        rts
+++     lda #128
        rts

!macro own_try .off {
        cmp BOARD + .off,x
        beq lb_own
}
!macro opp_count .off {
        lda BOARD + .off,x
        cmp lb_opp
        bne +
        iny
        iny
+
}

; leaf_best: the depth-1 search of ply X without making the moves: the best move's gain
leaf_best
        lda p_side,x
        sta lb_side
        eor #3
        sta lb_opp
        lda #0
        sta lb_best                     ; best gain + 1, 0 for no move
        ldx #0
lb_loop cpx ncells
        bne +
        jmp lb_done
+       stx g_pos
        lda CELLS,x
        tax
        lda BOARD,x
        bne lb_skip
        lda lb_side
        +own_try N1_0
        +own_try N1_1
        +own_try N1_2
        +own_try N1_3
        +own_try N1_4
        +own_try N1_5
        +own_try R2_0
        +own_try R2_1
        +own_try R2_2
        +own_try R2_3
        +own_try R2_4
        +own_try R2_5
        +own_try R2_6
        +own_try R2_7
        +own_try R2_8
        +own_try R2_9
        +own_try R2_10
        +own_try R2_11
lb_skip ldx g_pos
        inx
        jmp lb_loop
lb_own  ldy #2                          ; a clone gains 1, a jump 0 (+1)
        cmp BOARD + N1_0,x
        beq +
        cmp BOARD + N1_1,x
        beq +
        cmp BOARD + N1_2,x
        beq +
        cmp BOARD + N1_3,x
        beq +
        cmp BOARD + N1_4,x
        beq +
        cmp BOARD + N1_5,x
        beq +
        dey
+       +opp_count N1_0                 ; two for every piece it turns
        +opp_count N1_1
        +opp_count N1_2
        +opp_count N1_3
        +opp_count N1_4
        +opp_count N1_5
        cpy lb_best
        bcc +
        sty lb_best
+       jmp lb_skip
lb_done ldx ply
        ldy p_side,x
        lda lb_best
        bne +
        jsr terminal
        ldx ply
        jmp clamp
+       jsr eval
        clc
        adc lb_best
        sec
        sbc #1
        ldx ply
        jmp clamp

; search: the value of ply's position for p_side, between p_alpha and p_beta
search
        ldx ply
        lda p_depth,x
        bne +
        ldy p_side,x
        jsr eval
        jmp clamp
+       inc nodes
        bne +
        inc nodes+1
+       lda budget+1                    ; nodes > budget: give up
        cmp nodes+1
        bcc s_abort_far
        bne +
        lda budget
        cmp nodes
        bcs +
s_abort_far
        jmp s_abort
+       lda p_depth,x
        cmp #1
        bne +
        jmp leaf_best
+       jsr set_lists
        lda p_side,x
        sta g_side
        jsr gen
        ldx ply
        sta p_n,x
        cmp #0
        bne +
        ldy p_side,x
        jsr terminal
        ldx ply
        jmp clamp
+       lda #0
        sta p_i,x
s_loop  ldx ply
        jsr s_make
        ldx ply                         ; the child: the other side, a ply deeper, the window turned round
        lda p_side,x
        eor #3
        sta p_side+1,x
        lda p_depth,x
        sec
        sbc #1
        sta p_depth+1,x
        lda p_beta,x
        +neg
        sta p_alpha+1,x
        lda p_alpha,x
        +neg
        sta p_beta+1,x
        inc ply
        jsr search
        dec ply
        +neg
        sta s_v
        ldx ply
        jsr s_unmake
        ldx ply
        lda abort
        bne s_alpha
        lda s_v
        cmp p_beta,x
        bcc +
        lda p_beta,x
        rts
+       cmp p_alpha,x
        beq +
        bcc +
        sta p_alpha,x
+       inc p_i,x
        lda p_i,x
        cmp p_n,x
        bne s_loop
s_alpha lda p_alpha,x
        rts
s_abort lda #1
        sta abort
        lda p_alpha,x
        rts

; s_make / s_unmake: ply X's move number p_i
s_make
        jsr s_move
        jsr play
        ldx ply
        lda m_f0
        sta p_f0,x
        rts
s_unmake
        jsr s_move
        ldx ply
        lda p_f0,x
        sta m_f0
        jmp undo
s_move
        jsr set_lists
        ldy p_i,x
        lda (mt),y
        sta m_to
        lda (mf),y
        sta m_from
        lda p_side,x
        jmp set_side

; choose: the move of side A at level X (opponent number) into m_to / m_from; C clear when it cannot move
choose
        sta c_side
        lda opp_depth,x
        sta c_depth
        lda opp_budget_lo,x
        sta budget
        lda opp_budget_hi,x
        sta budget+1
        lda #0
        sta ply
        sta nodes
        sta nodes+1
        sta abort
        tax
        jsr set_lists
        lda c_side
        sta p_side
        sta g_side
        jsr gen
        sta p_n
        bne +
        clc
        rts
+       lda #0                          ; shuffle
        sta c_i
-       jsr rnd
--      cmp p_n
        bcc +
        sbc p_n
        jmp --
+       tay
        ldx c_i
        jsr swap_moves
        inc c_i
        lda c_i
        cmp p_n
        bne -
        lda #1
        sta c_d
c_depth_loop
        lda c_d
        cmp c_depth
        beq +
        bcs c_done
+       lda #SCORE_MIN
        sta c_alpha
        lda #0
        sta c_best
        sta p_i
c_move  ldx #0
        stx ply
        jsr s_make
        lda c_side
        eor #3
        sta p_side+1
        lda c_d
        sec
        sbc #1
        sta p_depth+1
        lda #SCORE_MIN
        sta p_alpha+1
        lda c_alpha
        +neg
        sta p_beta+1
        lda #1
        sta ply
        jsr search
        +neg
        sta s_v
        ldx #0
        stx ply
        jsr s_unmake
        lda abort
        bne c_done
        lda s_v
        cmp c_alpha
        beq +
        bcc +
        sta c_alpha
        lda p_i
        sta c_best
+       inc p_i
        lda p_i
        cmp p_n
        bne c_move
        ldx #0                          ; the best move first for the next depth
        ldy c_best
        jsr swap_moves
        inc c_d
        jmp c_depth_loop
c_done  ldx #0
        jsr set_lists
        ldy #0
        lda (mt),y
        sta m_to
        lda (mf),y
        sta m_from
        sec
        rts

; swap_moves: swaps moves X and Y of the root list
swap_moves
        lda MV_TO,x
        sta tmp1
        lda MV_TO,y
        sta MV_TO,x
        lda tmp1
        sta MV_TO,y
        lda MV_FROM,x
        sta tmp1
        lda MV_FROM,y
        sta MV_FROM,x
        lda tmp1
        sta MV_FROM,y
        rts
