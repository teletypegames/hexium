; Hexium - title, campaign, free play, two players, password, the end and the self-test

LOGO_W      = 24
LOGO_ROWS   = 4
LEVELS      = 3

; title: the title screen until the player picks a mode
title
        jsr cursor_hide
        jsr clear_screen
        jsr draw_logo
        lda #<title_texts
        sta ptr4
        lda #>title_texts
        sta ptr4+1
        jsr print_list
        jsr draw_title_state
        jsr wait_release
title_loop
        jsr wait_frame
        jsr read_input
        jsr any_press
        bcs title_campaign
        lda key
        cmp #'1'
        beq title_campaign
        cmp #'2'
        bne +
        lda #0
        sta two_players
        jsr free_play
        jmp title
+       cmp #'3'
        bne +
        lda #1
        sta two_players
        jsr free_play
        jmp title
+       cmp #'P'
        bne +
        jsr password
        jmp title
+       cmp #'M'
        bne title_loop
        jsr music_toggle
        jsr draw_title_state
        jmp title_loop
title_campaign
        jsr campaign
        jmp title

; draw_title_state: the music switch and the campaign's board
draw_title_state
        lda #GREY
        sta text_col
        lda #<txt_music_on
        ldx #>txt_music_on
        ldy music_on
        bne +
        lda #<txt_music_off
        ldx #>txt_music_off
+       jsr set_text
        ldx #26
        ldy #16
        jsr print
        lda #WHITE
        sta text_col
        lda #<txt_campaign_at
        ldx #>txt_campaign_at
        jsr set_text
        ldx #11
        ldy #19
        jsr print
        lda camp_board
        clc
        adc #1
        ldx #27
        ldy #19
        jmp print_num2

; draw_logo: HEXIUM in bead characters, a colour a letter
draw_logo
        lda #0
        sta tmp3                        ; row
dl_row  lda #0
        sta tmp4                        ; column
dl_col  lda tmp4                        ; columns 0-15 are CH_LOGO + 16 a row, 16-23 CH_LOGO + 64 + 16 a row
        cmp #16
        bcc +
        clc
        adc #64 - 16
+       sta tmp1
        lda tmp3
        asl
        asl
        asl
        asl
        clc
        adc tmp1
        adc #CH_LOGO
        sta tmp2
        lda tmp4
        lsr
        lsr
        tax
        lda logo_colours,x
        sta text_col
        lda tmp4
        clc
        adc #LOGO_X
        tax
        lda tmp3
        clc
        adc #LOGO_Y
        tay
        lda tmp2
        jsr put_char
        inc tmp4
        lda tmp4
        cmp #LOGO_W
        bne dl_col
        inc tmp3
        lda tmp3
        cmp #LOGO_ROWS
        bne dl_row
        rts
logo_colours !byte LRED, CYAN, YELLOW, LGREEN, LBLUE, PURPLE

; print_list: the texts at ptr4: column, row, colour, zero-terminated text; $ff ends the list
print_list
        ldy #0
        lda (ptr4),y
        cmp #$ff
        bne +
        rts
+       sta tmp5
        iny
        lda (ptr4),y
        sta tmp6
        iny
        lda (ptr4),y
        sta text_col
        lda ptr4
        clc
        adc #3
        sta ptr3
        lda ptr4+1
        adc #0
        sta ptr3+1
        ldx tmp5
        ldy tmp6
        jsr print
        iny                             ; past the text and its zero
        tya
        clc
        adc ptr3
        sta ptr4
        lda ptr3+1
        adc #0
        sta ptr4+1
        jmp print_list

; campaign: the boards in order against their opponents, from camp_board
campaign
        lda camp_board
        sta board_no
cp_board
        jsr intro
        bcc +
        rts
+       lda board_no
        jsr load_board
        lda #CTRL_PORT2
        sta ctrl_a
        lda board_opp
        sta ctrl_b
        lda #<txt_you
        sta name_a
        lda #>txt_you
        sta name_a+1
        ldx board_opp
        lda opp_name_lo,x
        sta name_b
        lda opp_name_hi,x
        sta name_b+1
        jsr new_seed
        jsr play_game
        cmp #RESULT_QUIT
        bne +
        rts
+       lda cnt+SIDE_A
        cmp cnt+SIDE_B
        beq ++
        bcc ++
        lda #<txt_you_win
        ldx #>txt_you_win
        jsr result
        inc board_no
        lda board_no
        cmp #BOARD_COUNT
        bne +
        lda #0
        sta camp_board
        jmp ending
+       cmp camp_board
        bcc cp_board
        sta camp_board
        jmp cp_board
++      lda #<txt_you_lose
        ldx #>txt_you_lose
        jsr result
        jmp cp_board

; intro: the board's number, name and opponent, and the password at the start of a group; C set to quit
intro
        jsr cursor_hide
        jsr clear_screen
        lda board_no
        jsr load_board
        lda #WHITE
        sta text_col
        lda #<txt_board
        ldx #>txt_board
        jsr set_text
        ldx #15
        ldy #5
        jsr print
        lda board_no
        clc
        adc #1
        ldx #22
        ldy #5
        jsr print_num2
        lda #YELLOW
        sta text_col
        lda #<board_name
        ldx #>board_name
        jsr set_text
        ldy #7
        jsr print_centre_trim
        lda #COL_B
        sta text_col
        lda #<txt_opponent
        ldx #>txt_opponent
        jsr set_text
        ldx #9
        ldy #11
        jsr print
        ldx board_opp
        lda opp_name_lo,x
        sta ptr3
        lda opp_name_hi,x
        sta ptr3+1
        ldx #19
        ldy #11
        jsr print
        lda #GREY
        sta text_col
        ldx board_opp
        lda opp_line_lo,x
        sta ptr3
        lda opp_line_hi,x
        sta ptr3+1
        ldy #13
        jsr print_centre
        lda board_no                    ; a group's first board shows its password
        beq +
        jsr group_of
        cpx #0
        bne +
        lda #LBLUE
        sta text_col
        lda #<txt_password
        ldx #>txt_password
        jsr set_text
        ldx #12
        ldy #17
        jsr print
        lda board_no
        jsr group_of
        tya
        asl
        asl
        clc
        adc #<passwords
        sta ptr3
        lda #>passwords
        adc #0
        sta ptr3+1
        lda #WHITE
        sta text_col
        ldy #3
-       lda (ptr3),y
        sta pw_text,y
        dey
        bpl -
        lda #0
        sta pw_text+4
        lda #<pw_text
        ldx #>pw_text
        jsr set_text
        ldx #23
        ldy #17
        jsr print
+       lda #<txt_press_fire
        ldx #>txt_press_fire
        jsr hint
        jsr wait_release
-       jsr wait_frame
        jsr read_input
        lda key
        cmp #KEY_STOP
        bne +
        sec
        rts
+       jsr any_press
        bcc -
        clc
        rts

; group_of: board A's group in Y and its place in the group in X
group_of
        ldy #0
-       cmp #GROUP
        bcc +
        sbc #GROUP
        iny
        bne -
+       tax
        rts

; print_centre_trim: like print_centre, without the trailing spaces of a board name
print_centre_trim
        sty tmp2
        ldy #NAME_LEN
-       dey
        bmi +
        lda (ptr3),y
        cmp #CH_SPACE
        beq -
+       iny
        tya
        lsr
        sta tmp1
        lda #20
        sec
        sbc tmp1
        tax
        ldy tmp2
        jsr set_pos
        ldy #0
-       cpy #NAME_LEN
        beq +
        lda (ptr3),y
        sta (ptr1),y
        lda text_col
        sta (ptr2),y
        iny
        bne -
+       rts

; result: the end of a game: message A (low), X (high) and the score, until fire
result
        jsr set_text
        lda #WHITE
        sta text_col
        ldy #23
        jsr print_centre
        lda cnt+SIDE_A
        cmp cnt+SIDE_B
        beq +
        bcc ++
        lda #SFX_WIN
        bne +++
++      lda #SFX_LOSE
        bne +++
+       lda #SFX_SELECT
+++     jsr sfx
        lda #<txt_press_fire
        ldx #>txt_press_fire
        jsr hint
        jsr wait_release
-       jsr wait_frame
        jsr read_input
        jsr any_press
        bcc -
        rts

; free_play: pick a board (and a level against the computer), play, and again; two_players set for two players
free_play
        lda #0
        sta board_no
fp_show jsr cursor_hide
        jsr clear_screen
        lda board_no
        jsr load_board
        jsr draw_board
        lda #WHITE
        sta text_col
        lda #<board_name
        ldx #>board_name
        jsr set_text
        ldx #2
        ldy #1
        jsr print
        lda #DGREY
        sta text_col
        lda #8
        sta frame_w
        lda #17
        sta frame_h
        ldx #PANEL_X
        ldy #3
        jsr draw_frame
        lda #GREY
        sta text_col
        lda #<txt_board
        ldx #>txt_board
        jsr set_text
        ldx #PANEL_X+2
        ldy #5
        jsr print
        lda #WHITE
        sta text_col
        lda board_no
        clc
        adc #1
        ldx #PANEL_X+3
        ldy #6
        jsr print_num2
        lda two_players
        bne +
        lda #GREY
        sta text_col
        lda #<txt_level
        ldx #>txt_level
        jsr set_text
        ldx #PANEL_X+2
        ldy #9
        jsr print
        lda #YELLOW
        sta text_col
        ldx free_level
        lda level_name_lo,x
        sta ptr3
        lda level_name_hi,x
        sta ptr3+1
        ldx #PANEL_X+2
        ldy #10
        jsr print
+       lda #<txt_free_hint
        ldx #>txt_free_hint
        jsr hint
        jsr wait_release
fp_loop jsr wait_frame
        jsr read_input
        lda key
        cmp #KEY_STOP
        bne +
        rts
+       jsr any_press
        bcs fp_start
        lda joy_new
        and #JOY_LEFT
        beq +
        dec board_no
        bpl ++
        lda #BOARD_COUNT-1
        sta board_no
++      jmp fp_show
+       lda joy_new
        and #JOY_RIGHT
        beq +
        inc board_no
        lda board_no
        cmp #BOARD_COUNT
        bcc ++
        lda #0
        sta board_no
++      jmp fp_show
+       lda two_players
        bne fp_loop
        lda joy_new
        and #JOY_UP
        beq +
        lda free_level
        beq +
        dec free_level
        jmp fp_show
+       lda joy_new
        and #JOY_DOWN
        beq fp_loop
        lda free_level
        cmp #LEVELS-1
        bcs fp_loop
        inc free_level
        jmp fp_show
fp_start
        lda board_no
        jsr load_board
        lda #CTRL_PORT2
        sta ctrl_a
        lda two_players
        beq +
        lda #CTRL_PORT1
        sta ctrl_b
        lda #<txt_red
        sta name_a
        lda #>txt_red
        sta name_a+1
        lda #<txt_cyan
        sta name_b
        lda #>txt_cyan
        sta name_b+1
        jmp ++
+       ldx free_level
        lda level_opp,x
        sta ctrl_b
        tax
        lda #<txt_you
        sta name_a
        lda #>txt_you
        sta name_a+1
        lda opp_name_lo,x
        sta name_b
        lda opp_name_hi,x
        sta name_b+1
++      jsr new_seed
        jsr play_game
        cmp #RESULT_QUIT
        beq +
        jsr free_result
+       jmp fp_show

; free_result: who won a free game
free_result
        lda cnt+SIDE_A
        cmp cnt+SIDE_B
        bne +
        lda #<txt_draw
        ldx #>txt_draw
        jmp result
+       bcc +
        lda #<txt_red_wins
        ldx #>txt_red_wins
        jmp result
+       lda #<txt_cyan_wins
        ldx #>txt_cyan_wins
        jmp result

level_opp       !byte 1, 2, 4           ; easy, normal, hard: moss, quartz, iridium
level_name_lo   !byte <txt_easy, <txt_normal, <txt_hard
level_name_hi   !byte >txt_easy, >txt_normal, >txt_hard

; new_seed: a seed for the computer from the frame counter
new_seed
        lda frame_count
        ora #1
        sta seed
        lda frame_count+1
        eor #$5a
        sta seed+1
        rts

; password: four letters start the campaign at their group
password
        jsr clear_screen
        lda #WHITE
        sta text_col
        lda #<txt_enter_password
        ldx #>txt_enter_password
        jsr set_text
        ldy #8
        jsr print_centre
        lda #0
        sta pw_len
        jsr wait_release
        jmp password_show
password_loop
        jsr wait_frame
        jsr read_input
        lda key
        beq password_loop
        cmp #KEY_STOP
        bne +
        rts
+       cmp #KEY_DEL
        bne +
        lda pw_len
        beq password_loop
        dec pw_len
        jmp password_show
+       cmp #KEY_RETURN
        beq password_check
        cmp #'A'
        bcc password_loop
        cmp #'Z'+1
        bcs password_loop
        ldx pw_len
        cpx #4
        bcs password_loop
        sec
        sbc #'A'-1
        sta pw_text,x
        inc pw_len
password_show
        ldx pw_len
-       cpx #4
        bcs +
        lda #CH_DOT
        sta pw_text,x
        inx
        bne -
+       lda #0
        sta pw_text+4
        lda #YELLOW
        sta text_col
        lda #<pw_text
        ldx #>pw_text
        jsr set_text
        ldx #18
        ldy #11
        jsr print
        jmp password_loop
password_check
        lda pw_len
        cmp #4
        bne password_loop
        lda #0
        sta tmp1                        ; group
        lda #<passwords
        sta ptr3
        lda #>passwords
        sta ptr3+1
--      ldy #3
-       lda (ptr3),y
        cmp pw_text,y
        bne +
        dey
        bpl -
        lda tmp1                        ; found: the group's first board
        asl
        asl
        adc tmp1
        sta camp_board
        lda #SFX_WIN
        jmp sfx
+       lda ptr3
        clc
        adc #4
        sta ptr3
        bcc +
        inc ptr3+1
+       inc tmp1
        lda tmp1
        cmp #GROUP_COUNT
        bne --
        lda #SFX_BUZZ
        jsr sfx
        lda #0
        sta pw_len
        jmp password_show

; ending: after the last board
ending
        jsr cursor_hide
        jsr clear_screen
        jsr draw_logo
        lda #<ending_texts
        sta ptr4
        lda #>ending_texts
        sta ptr4+1
        jsr print_list
        lda #SFX_WIN
        jsr sfx
        jsr wait_release
-       jsr wait_frame
        jsr read_input
        jsr any_press
        bcc -
        rts

!ifdef AUTOPLAY {
; selftest: plays the test games computer against computer and checks how each one ends
selftest
        lda #1
        sta instant
        jsr clear_screen
        lda #WHITE
        sta text_col
        lda #<txt_selftest
        ldx #>txt_selftest
        jsr set_text
        ldx #2
        ldy #1
        jsr print
        lda #0
        sta t_no
        sta t_failed
st_next lda t_no
        asl                             ; ten bytes a test
        sta tmp1
        asl
        asl
        clc
        adc tmp1
        tax
        stx t_rec
        lda tests,x
        jsr load_board
        ldx t_rec
        lda tests+1,x
        sta ctrl_a
        lda tests+2,x
        sta ctrl_b
        lda tests+3,x
        sta seed
        lda tests+4,x
        sta seed+1
        lda #<txt_cpu
        sta name_a
        sta name_b
        lda #>txt_cpu
        sta name_a+1
        sta name_b+1
        lda #0
        sta t_max
        sta t_max+1
        jsr play_game
        ldx t_no
        lda t_max                       ; the longest computer move of the game, in frames
        sta t_max_lo,x
        lda t_max+1
        sta t_max_hi,x
        lda #0
        sta t_pass,x
        ldx t_rec
        lda cnt+SIDE_A
        cmp tests+5,x
        bne +
        lda cnt+SIDE_B
        cmp tests+6,x
        bne +
        lda plies
        cmp tests+7,x
        bne +
        lda check
        cmp tests+8,x
        bne +
        lda check+1
        cmp tests+9,x
        bne +
        ldx t_no
        inc t_pass,x
        dec t_failed
+       inc t_failed
        inc t_no
        lda t_no
        cmp #TEST_COUNT
        beq +
        jmp st_next
+       jsr clear_screen                ; a line a test: ok / fail and the longest move in frames
        lda #0
        sta t_no
st_print
        lda #WHITE
        sta text_col
        lda #<txt_test
        ldx #>txt_test
        jsr set_text
        lda t_no
        clc
        adc #3
        tay
        ldx #4
        jsr print
        lda t_no
        clc
        adc #1
        tax
        lda t_no
        clc
        adc #3
        tay
        txa
        ldx #9
        jsr print_num2
        ldx t_no
        lda t_pass,x
        beq +
        lda #LGREEN
        sta text_col
        lda #<txt_ok
        ldx #>txt_ok
        jmp ++
+       lda #LRED
        sta text_col
        lda #<txt_fail
        ldx #>txt_fail
++      jsr set_text
        lda t_no
        clc
        adc #3
        tay
        ldx #13
        jsr print
        lda #GREY
        sta text_col
        lda #<txt_frames
        ldx #>txt_frames
        jsr set_text
        lda t_no
        clc
        adc #3
        tay
        ldx #19
        jsr print
        ldx t_no
        lda t_max_hi,x
        ldy t_max_lo,x
        tax
        lda t_no
        clc
        adc #3
        sta tmp6
        tya
        ldy tmp6
        jsr print_num4
        inc t_no
        lda t_no
        cmp #TEST_COUNT
        beq +
        jmp st_print
+       lda #WHITE                      ; the summary
        sta text_col
        lda t_failed
        bne +
        lda #<txt_all_ok
        ldx #>txt_all_ok
        jmp ++
+       lda #<txt_some_failed
        ldx #>txt_some_failed
++      jsr set_text
        ldy #TEST_COUNT + 5
        jsr print_centre
-       jmp -
}
