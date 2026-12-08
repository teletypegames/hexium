; Hexium - one game: turns, the player's moves, the computer's moves, the end
;
; ctrl_a / ctrl_b say who plays a side: CTRL_PORT2 or CTRL_PORT1 for a player
; with that joystick, otherwise the number of a computer opponent.

CTRL_PORT2  = $80
CTRL_PORT1  = $81
RESULT_DONE = 0
RESULT_QUIT = 1
FLIP_FRAMES = 3
REPEAT_WAIT = 14
REPEAT_STEP = 6

; play_game: the board loaded, ctrl_a, ctrl_b, name_a, name_b and seed set; A = RESULT_DONE or RESULT_QUIT
play_game
        lda #0
        sta fsp
        sta plies
        sta check
        sta check+1
        lda #SIDE_A
        sta turn
        jsr clear_screen
        jsr draw_board
        jsr draw_panel
        lda #$ff
        sta cur_a
        sta cur_b
pg_turn jsr draw_counts
        lda plies
        cmp #MAX_PLIES
        bcs pg_end
        ldx #0
        jsr set_lists
        lda turn
        sta g_side
        jsr gen
        bne +
        jsr fill_rest                   ; no move: the other side takes every empty cell
        jmp pg_end
+       ldx turn
        lda ctrl_a-1,x
        bmi +
        jsr cpu_turn
        jmp ++
+       jsr human_turn
        bcc ++
        jsr cursor_hide
        lda #RESULT_QUIT
        rts
++      jsr apply_move
        lda check                       ; check = rol(check) xor (from << 8 | to)
        asl
        rol check+1
        adc #0
        eor m_to
        sta check
        lda check+1
        eor m_from
        sta check+1
        inc plies
        lda turn
        eor #3
        sta turn
        jmp pg_turn
pg_end  jsr cursor_hide
        jsr draw_counts
        lda #RESULT_DONE
        rts

; fill_rest: the side not to move takes every empty cell
fill_rest
        lda turn
        eor #3
        sta tmp3
        ldx #0
-       cpx ncells
        beq +
        stx tmp4
        lda CELLS,x
        tax
        lda BOARD,x
        bne ++
        lda tmp3
        sta BOARD,x
        ldy tmp3
        lda cnt,y
        clc
        adc #1
        sta cnt,y
        jsr draw_cell
        lda instant
        bne ++
        lda #SFX_FLIP
        jsr sfx
        lda #2
        jsr wait_frames
++      ldx tmp4
        inx
        bne -
+       rts

; cpu_turn: the computer opponent A chooses m_to / m_from
cpu_turn
        tax
        stx tmp3
        lda instant
        bne +
        lda #<txt_thinking
        ldx #>txt_thinking
        jsr hint
        ldx tmp3
+
!ifdef AUTOPLAY {
        lda frame_count
        sta t_start
        lda frame_count+1
        sta t_start+1
        ldx tmp3
}
        lda turn
        jsr choose
!ifdef AUTOPLAY {
        lda frame_count                 ; the self-test keeps the longest move
        sec
        sbc t_start
        tax
        lda frame_count+1
        sbc t_start+1
        cmp t_max+1
        bcc ++
        bne +
        cpx t_max
        bcc ++
+       sta t_max+1
        stx t_max
++
}
        lda instant
        bne +
        jsr clear_hint
        lda #12
        jsr wait_frames
+       rts

; apply_move: makes m_to / m_from for turn and shows it
apply_move
        lda turn
        jsr set_side
        jsr play
        lda instant
        beq +
        jsr show_final
        lda #0
        sta fsp
        rts
+       lda m_from                      ; a jump empties its cell
        cmp #CLONE
        beq +
        tax
        jsr draw_cell
        lda #SFX_JUMP
        bne ++
+       lda #SFX_CLONE
++      jsr sfx
        ldx m_to                        ; the new piece grows
        ldy turn
        lda side_col,y
        sta dc_col
        lda #CH_THIN
        jsr draw_cell_as
        lda #FLIP_FRAMES
        jsr wait_frames
        lda #CH_MID
        jsr draw_cell_as
        lda #FLIP_FRAMES
        jsr wait_frames
        jsr draw_cell
        lda m_nf                        ; the turned pieces shrink in the old colour and grow in the new one
        beq am_done
        lda #SFX_FLIP
        jsr sfx
        lda #0
        sta tmp3
-       ldx tmp3
        lda flip_char,x
        ldy flip_side,x
        bne +
        ldy m_opp
        jmp ++
+       ldy m_side
++      jsr draw_flips
        lda #FLIP_FRAMES
        jsr wait_frames
        inc tmp3
        lda tmp3
        cmp #6
        bne -
am_done lda #0
        sta fsp
        rts
flip_char   !byte CH_FULL, CH_MID, CH_THIN, CH_THIN, CH_MID, CH_FULL
flip_side   !byte 0, 0, 0, 1, 1, 1      ; 0 the old colour, 1 the new

; draw_flips: the turned cells as characters A in side Y's colour
draw_flips
        sta tmp4
        lda side_col,y
        sta dc_col
        ldy m_f0
-       cpy fsp
        beq +
        sty tmp5
        ldx FLIPS,y
        lda tmp4
        jsr draw_cell_as
        ldy tmp5
        iny
        bne -
+       rts

; show_final: the cells the move changed, without animation
show_final
        ldx m_to
        jsr draw_cell
        lda m_from
        cmp #CLONE
        beq +
        tax
        jsr draw_cell
+       ldy m_f0
-       cpy fsp
        beq +
        sty tmp5
        ldx FLIPS,y
        jsr draw_cell
        ldy tmp5
        iny
        bne -
+       rts

; human_turn: the player of turn picks m_to / m_from with the joystick; C set to quit
human_turn
        lda #<txt_your_move
        ldx #>txt_your_move
        jsr hint
        lda #$ff
        sta sel
        ldx turn                        ; the cursor where this side left it, or on its first piece
        lda cur_a-1,x
        cmp #$ff
        bne +
        jsr first_own
+       sta cursor
        lda #0
        sta repeat
        jsr wait_release
ht_loop jsr wait_frame
        jsr read_input
        ldx turn
        lda ctrl_a-1,x
        cmp #CTRL_PORT1
        beq +
        lda joy
        sta hj
        lda joy_new
        sta hj_new
        jmp ++
+       lda joy1
        sta hj
        lda joy1_new
        sta hj_new
++      lda key
        cmp #KEY_STOP
        bne +
        jsr unhighlight
        sec
        rts
+       lda frame_count                 ; the cursor flashes
        and #8
        beq +
        lda #WHITE
        bne ++
+       lda #GREY
++      ldx cursor
        jsr cursor_show
        lda hj_new
        and #JOY_FIRE
        bne ht_fire
        lda key
        cmp #KEY_SPACE
        beq ht_fire
        cmp #KEY_RETURN
        beq ht_fire
        jsr steer
        jmp ht_loop
ht_fire ldx cursor
        lda BOARD,x
        cmp turn
        bne +
        jsr unhighlight                 ; one of ours: select it
        lda cursor
        sta sel
        jsr highlight
        lda #SFX_SELECT
        jsr sfx
        jmp ht_loop
+       cmp #EMPTY
        bne ht_buzz
        lda sel
        cmp #$ff
        beq ht_buzz
        tax
        lda cursor
        jsr is_clone
        bne +
        sta m_to
        lda #CLONE
        sta m_from
        jmp ht_done
+       jsr is_jump
        bne ht_buzz
        sta m_to
        stx m_from
ht_done jsr unhighlight
        ldx turn
        lda cursor
        sta cur_a-1,x
        jsr cursor_hide
        jsr clear_hint
        clc
        rts
ht_buzz lda #SFX_BUZZ
        jsr sfx
        jmp ht_loop

; first_own: A = the first cell of turn's pieces
first_own
        ldx #0
-       lda CELLS,x
        tay
        lda BOARD,y
        cmp turn
        beq +
        inx
        cpx ncells
        bne -
        ldx #0
+       lda CELLS,x
        rts

; highlight / unhighlight: the selected piece and the cells it can move to
highlight
        lda #1
        bne +
unhighlight
        lda sel
        cmp #$ff
        bne ++
        rts
++      lda #0
+       sta tmp3
        ldx sel
        ldy turn
        lda side_col,y
        ldy tmp3
        beq +
        lda #COL_SELECT
+       sta dc_col
        lda #CH_FULL
        jsr draw_cell_as
        ldy #5
-       lda #COL_CLONE
        jsr hl_target
        dey
        bpl -
        ldy #11
-       lda #COL_JUMP
        jsr hl_target_jump
        dey
        bpl -
        lda tmp3
        bne +
        lda #$ff
        sta sel
+       rts
; hl_target: the empty cell at neighbour offset Y of sel in colour A when highlighting (Y kept)
hl_target
        sta tmp4
        lda sel
        clc
        adc n1_offsets,y
        jmp hl_cell
hl_target_jump
        sta tmp4
        lda sel
        clc
        adc r2_offsets,y
hl_cell tax
        lda BOARD,x
        bne +
        lda tmp3
        bne ++
        lda #COL_EMPTY
        sta tmp4
++      lda tmp4
        sta dc_col
        sty tmp5
        lda #CH_EMPTY
        jsr draw_cell_as
        ldy tmp5
+       rts

; steer: moves the cursor with hj / hj_new, with auto repeat
steer
        lda hj
        and #JOY_UP | JOY_DOWN | JOY_LEFT | JOY_RIGHT
        bne +
        sta repeat
        rts
+       sta tmp1
        lda hj_new
        and #JOY_UP | JOY_DOWN | JOY_LEFT | JOY_RIGHT
        beq +
        lda #REPEAT_WAIT
        sta repeat
        jmp st_move
+       dec repeat
        beq +
        rts
+       lda #REPEAT_STEP
        sta repeat
st_move ldx tmp1
        lda steer_offset,x
        bne +
        rts
+       cmp #STEER_UP                   ; straight up or down: alternate left and right, to stay in the column
        bne +
        lda toggle
        eor #1
        sta toggle
        tay
        lda steer_up,y
        jmp st_try
+       cmp #STEER_DOWN
        bne st_try
        lda toggle
        eor #1
        sta toggle
        tay
        lda steer_down,y
st_try  sta tmp2                        ; step over holes, at most eight cells, never off the grid
        lda cursor
        sta tmp3
        lda #8
        sta tmp4
-       lda tmp3
        clc
        adc tmp2
        sta tmp3
        cmp #GRID_W * GRID_W
        bcs st_none
        tax
        lda grid_q,x
        cmp #2
        bcc st_none
        cmp #2 + SIDE
        bcs st_none
        lda grid_r,x
        cmp #2
        bcc st_none
        cmp #2 + SIDE
        bcs st_none
        lda BOARD,x
        cmp #WALL
        bne +
        dec tmp4
        bne -
st_none rts
+       stx cursor
        lda #SFX_MOVE
        jmp sfx

; the step for each joystick direction
STEER_UP    = $80
STEER_DOWN  = $81
steer_offset
        !byte 0, STEER_UP, STEER_DOWN, 0
        !byte -1 & $ff, -GRID_W & $ff, GRID_W - 1, 0
        !byte 1, (1 - GRID_W) & $ff, GRID_W + 1, 0
        !byte 0, 0, 0, 0
steer_up    !byte -GRID_W & $ff, (1 - GRID_W) & $ff
steer_down  !byte GRID_W - 1, GRID_W

grid_q
!for i, 0, GRID_W * GRID_W - 1 { !byte i - (i DIV GRID_W) * GRID_W }
grid_r
!for i, 0, GRID_W * GRID_W - 1 { !byte i DIV GRID_W }
