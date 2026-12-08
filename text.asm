; Hexium - texts (screen codes)

txt_music_on        !scr "on ", 0
txt_music_off       !scr "off", 0
txt_campaign_at     !scr "campaign: board", 0
txt_thinking        !scr "thinking...", 0
txt_your_move       !scr "fire: pick a piece, then a cell", 0
txt_press_fire      !scr "press fire", 0
txt_board           !scr "board", 0
txt_opponent        !scr "opponent:", 0
txt_password        !scr "password:", 0
txt_you             !scr "you", 0
txt_red             !scr "red", 0
txt_cyan            !scr "cyan", 0
txt_you_win         !scr "you win!", 0
txt_you_lose        !scr "the board is lost. again!", 0
txt_red_wins        !scr "red wins!", 0
txt_cyan_wins       !scr "cyan wins!", 0
txt_draw            !scr "a draw.", 0
txt_level           !scr "level", 0
txt_easy            !scr "easy  ", 0
txt_normal          !scr "normal", 0
txt_hard            !scr "hard  ", 0
txt_free_hint       !scr "left/right board  up/down level  fire", 0
txt_enter_password  !scr "enter the password, then return", 0

; column, row, colour, text
title_texts
        !byte 9, 9, WHITE
        !scr "a game of infection", 0
        !byte 11, 12, YELLOW
        !scr "1/fire   campaign", 0
        !byte 11, 13, GREY
        !scr "2        free play", 0
        !byte 11, 14, GREY
        !scr "3        two players", 0
        !byte 11, 15, GREY
        !scr "p        password", 0
        !byte 11, 16, GREY
        !scr "m        music", 0
        !byte 10, 23, DGREY
        !scr "2026 teletype games", 0
        !byte $ff

ending_texts
        !byte 9, 10, YELLOW
        !scr "every board is yours!", 0
        !byte 5, 12, WHITE
        !scr "the hexium queen bows. the hive", 0
        !byte 5, 13, WHITE
        !scr "glows in your colour from end to", 0
        !byte 5, 14, WHITE
        !scr "end.", 0
        !byte 13, 18, GREY
        !scr "press fire", 0
        !byte $ff

!ifdef AUTOPLAY {
txt_selftest        !scr "self-test", 0
txt_cpu             !scr "cpu", 0
txt_test            !scr "test", 0
txt_ok              !scr "ok  ", 0
txt_fail            !scr "fail", 0
txt_frames          !scr "frames", 0
txt_all_ok          !scr "all tests passed", 0
txt_some_failed     !scr "some tests failed", 0
}
