; Hexium - variables

frame_flag      !byte 0
frame_count     !word 0
joy             !byte 0
joy_new         !byte 0
joy1            !byte 0
joy1_new        !byte 0
key             !byte 0
text_col        !byte 0
sp_col          !byte 0
frame_w         !byte 0
frame_h         !byte 0
music_on        !byte 1
tune_tick       !byte 0
tune_pos        !byte 0
sfx_left        !byte 0
sfx_hi          !byte 0
sfx_slide       !byte 0
sfx_gate        !byte 0
pn_val          !word 0
pn_row          !byte 0
pn_col          !byte 0
pn_i            !byte 0

; the board
board_no        !byte 0
board_name      !fill NAME_LEN + 1, 0
board_opp       !byte 0
board_x0        !byte 0
board_y0        !byte 0
ncells          !byte 0
cnt             !fill 3, 0              ; pieces of each side (index SIDE_A, SIDE_B)

; rules
g_side          !byte 0
g_pos           !byte 0
g_n             !byte 0
m_to            !byte 0
m_from          !byte 0
m_side          !byte 0
m_opp           !byte 0
m_f0            !byte 0
m_nf            !byte 0
fsp             !byte 0

; search
seed            !word 1
ply             !byte 0
nodes           !word 0
budget          !word 0
abort           !byte 0
s_v             !byte 0
lb_side         !byte 0
lb_opp          !byte 0
lb_best         !byte 0
c_side          !byte 0
c_depth         !byte 0
c_d             !byte 0
c_i             !byte 0
c_alpha         !byte 0
c_best          !byte 0
p_side          !fill MAX_PLY + 1, 0
p_depth         !fill MAX_PLY + 1, 0
p_alpha         !fill MAX_PLY + 1, 0
p_beta          !fill MAX_PLY + 1, 0
p_n             !fill MAX_PLY + 1, 0
p_i             !fill MAX_PLY + 1, 0
p_f0            !fill MAX_PLY + 1, 0

; a game
ctrl_a          !byte 0
ctrl_b          !byte 0
name_a          !word 0
name_b          !word 0
turn            !byte 0
plies           !byte 0
check           !word 0
instant         !byte 0
cur_a           !byte 0
cur_b           !byte 0
cursor          !byte 0
sel             !byte 0
hj              !byte 0
hj_new          !byte 0
repeat          !byte 0
toggle          !byte 0
dc_col          !byte 0
dc_char         !byte 0
dc_cell         !byte 0

; menus
camp_board      !byte 0
two_players     !byte 0
free_level      !byte 1
pw_len          !byte 0
pw_text         !fill 5, 0

!ifdef AUTOPLAY {
MAX_TESTS = 16
t_no            !byte 0
t_rec           !byte 0
t_failed        !byte 0
t_start         !word 0
t_max           !word 0
t_pass          !fill MAX_TESTS, 0
t_max_lo        !fill MAX_TESTS, 0
t_max_hi        !fill MAX_TESTS, 0
}
