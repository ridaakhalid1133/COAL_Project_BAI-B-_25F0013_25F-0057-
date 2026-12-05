; =====================================================================
; data.asm  -  Module 1: all game variables, grouped by purpose
; =====================================================================

; ---- hero ----
mario_x         dw 0            ; world x (whole pixels)
mario_y         dw 0            ; top y (whole pixels)
mario_xf        db 0            ; fraction part of x
mario_yf        db 0            ; fraction part of y
mario_vx        dw 0            ; 8.8 velocity
mario_vy        dw 0            ; 8.8 velocity
mario_h         dw 16           ; 16 = Small, 32 = Super
hp              db 1            ; 1 = Small, 2 = Super
on_ground       db 0
jumping         db 0            ; 1 = rising from a jump (can be cut)
facing          db 0            ; 0 = right, 1 = left
invuln_timer    dw 0
stomp_chain     dw 0
prev_bottom     dw 0            ; feet position before this frame moved
falling_now     db 0            ; 1 = moving down (used by stomp test)
death_request   db 0            ; 1 = Small Mario was hurt
mario_hidden    db 0

; ---- enemies and mushrooms ----
entities        times ENTITY_COUNT * E_SIZE db 0
; start table: type, column, row
enemy_start     db TYPE_GOOMBA, 13, 9
                db TYPE_GOOMBA, 22, 9
                db TYPE_GOOMBA, 24, 9
                db TYPE_KOOPA,  33, 9
                db TYPE_KOOPA,  42, 9
                db TYPE_GOOMBA, 45, 9
                db TYPE_GOOMBA, 46, 9
pop_timer       db 0            ; coin that jumps out of a ? block
pop_x           dw 0
pop_y           dw 0

; ---- score ----
score_lo        dw 0            ; 32-bit score = score_hi:score_lo
score_hi        dw 0
coins           dw 0
lives           dw START_LIVES
time_bonus      dw 0

; points for stomp 1..10 in one jump (11th and later = 1-UP)
stomp_table     dw 100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000
; points for flag pole contact, feet in row 2..8
flag_table      dw 5000, 5000, 2000, 800, 400, 400, 100

; ---- clock and state ----
time_left       dw LEVEL_TIME
second_ticks    dw 0
camera_x        dw 0
game_state      dw GS_TITLE
state_timer     dw 0
win_phase       db 0
menu_choice     db 0
show_test       db 0
frame_count     dw 0

; ---- keys ----
key_state       times 128 db 0  ; 1 = key is held now
key_hit         times 128 db 0  ; set by the interrupt on each new press
key_new         times 128 db 0  ; presses seen by the current frame
old_kb_isr      dd 0

; ---- timer ----
ticks           dw 0
last_tick       dw 0
frame_ticks     dw 0            ; ticks passed since previous frame
bios_counter    dw 0            ; keeps the BIOS clock at 18.2 Hz
old_timer_isr   dd 0

; ---- video ----
buf_seg         dw 0            ; segment of the off-screen buffer
work_map        times MAP_BYTES db 0

; ---- text ----
msg_nomem       db "Not enough memory.$"
txt_title       db "SUPER MARIO ENGINE", 0
txt_start       db "START GAME", 0
txt_exit        db "EXIT", 0
txt_cursor      db ">", 0
txt_team1       db "RIDA    25F-0013", 0
txt_team2       db "FATIMA  25F-0057", 0
txt_score       db "SCORE", 0
txt_coins       db "COINS", 0
txt_world       db "WORLD", 0
txt_11          db "1-1", 0
txt_time        db "TIME", 0
txt_lives       db "LIVES", 0
txt_hp          db "HEALTH", 0
txt_x           db "X", 0
txt_paused      db "PAUSED", 0
txt_resume      db "P = RESUME   ESC = TITLE", 0
txt_worldname   db "WORLD 1-1", 0
txt_complete    db "LEVEL COMPLETE!", 0
txt_gameover    db "GAME OVER", 0
txt_final       db "FINAL SCORE", 0
txt_timeleft    db "TIME LEFT", 0
txt_times50     db "X 50 =", 0
txt_enter       db "PRESS ENTER", 0
txt_testname    db "COLOUR TEST  -  T = BACK", 0
test_colours    db COL_SKY, N, O, G, L, R, B, S, Y, W, D, K
