; =====================================================================
; winlose.asm  -  Module 15: death, win, end screens and restarting
; =====================================================================

; ---------------------------------------------------------------------
; ResetLevel - everything a new life needs (score and lives are kept)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ResetLevel:
        call ResetMap
        call ResetEnemies
        call ResetMario
        mov word [camera_x], 0
        mov word [time_left], LEVEL_TIME
        mov word [second_ticks], 0
        mov byte [pop_timer], 0
        ret

; ---------------------------------------------------------------------
; NewGame - reset score, coins and lives, then the level
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
NewGame:
        mov word [score_lo], 0
        mov word [score_hi], 0
        mov word [coins], 0
        mov word [lives], START_LIVES
        call ResetLevel
        ret

; ---------------------------------------------------------------------
; CountDown - take this frame's ticks off state_timer
; Inputs: none   Outputs: CF = 1 when the time is over   Changes: flags
; ---------------------------------------------------------------------
CountDown:
        push ax
        mov ax, [frame_ticks]
        cmp [state_timer], ax
        jbe .over
        sub [state_timer], ax
        clc
        pop ax
        ret
.over:
        mov word [state_timer], 0
        stc
        pop ax
        ret

; ---------------------------------------------------------------------
; StartDeath - freeze the game and begin the death animation
; Inputs (stack): pit (1 = fell into a pit, 0 = enemy or time)
; Outputs: none   Changes: none
; ---------------------------------------------------------------------
StartDeath:
        push bp
        mov bp, sp
        mov word [game_state], GS_DYING
        mov word [state_timer], DEATH_TICKS
        mov byte [hp], 0                ; both hearts empty
        mov byte [on_ground], 0         ; jumping pose
        mov word [invuln_timer], 0
        mov word [mario_vy], DEATH_HOP
        cmp word [bp+4], 1
        jne .done
        mov word [mario_vy], 0          ; pit: no hop, just keep falling
.done:
        pop bp
        ret 2

; ---------------------------------------------------------------------
; StateDying - fall without collisions, then lose a life
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StateDying:
        pusha
        cmp word [mario_y], 220         ; already below the screen
        jge .timer
        add word [mario_vy], GRAVITY
        mov ax, [mario_vy]
        add [mario_yf], al
        mov al, ah
        cbw
        adc [mario_y], ax
.timer:
        call DrawWorld
        call CountDown
        jnc .done
        dec word [lives]
        jz .game_over
        mov word [game_state], GS_LIFELOST
        mov word [state_timer], LIFELOST_TICKS
        jmp .done
.game_over:
        mov word [game_state], GS_GAMEOVER
.done:
        popa
        ret

; ---------------------------------------------------------------------
; ClearBlack - fill the whole buffer with black
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ClearBlack:
        push word 0
        push word 0
        push word SCREEN_W
        push word SCREEN_H
        push word COL_BLACK
        call FillRect
        ret

; ---------------------------------------------------------------------
; StateLifeLost - world name, Mario icon and lives left (2 seconds)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StateLifeLost:
        pusha
        call ClearBlack
        TEXT 133, 70, txt_worldname, COL_WHITE
        SPRITE 134, 92, spr_small_stand
        TEXT 158, 97, txt_x, COL_WHITE
        NUMBER 170, 97, lives, 2
        call CountDown
        jnc .done
        call ResetLevel
        mov word [game_state], GS_PLAYING
.done:
        popa
        ret

; ---------------------------------------------------------------------
; StartWin - flag points, snap to the pole
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StartWin:
        pusha
        mov bx, [mario_y]
        add bx, [mario_h]
        dec bx
        shr bx, 4                       ; row of Mario's feet
        cmp bx, 2
        jge .low
        mov bx, 2
.low:
        cmp bx, 8
        jle .points
        mov bx, 8
.points:
        sub bx, 2                       ; table starts at row 2
        shl bx, 1
        push word [flag_table+bx]
        call AddScore
        mov word [game_state], GS_WINSEQ
        mov word [state_timer], SLIDE_TICKS
        mov byte [win_phase], 0
        mov word [mario_x], POLE_X - 8
        mov word [mario_vx], 0
        mov word [mario_vy], 0
        mov word [invuln_timer], 0
        mov byte [on_ground], 0
        mov byte [facing], 0
        popa
        ret

; ---------------------------------------------------------------------
; StateWinSeq - slide down the pole, walk into the castle
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StateWinSeq:
        pusha
        cmp byte [win_phase], 1
        je .walk
        ; ---- phase 0: slide down to the base block (y = 144) ----
        mov ax, 144
        sub ax, [mario_h]               ; final top position
        cmp [mario_y], ax
        jge .slid
        add word [mario_y], 3
        cmp [mario_y], ax
        jle .timer0
.slid:
        mov [mario_y], ax
.timer0:
        call UpdateCamera
        call CountDown
        jnc .draw
        mov byte [win_phase], 1
        mov word [state_timer], WALK_TICKS
        mov ax, 160                     ; step down to the ground
        sub ax, [mario_h]
        mov [mario_y], ax
        mov word [mario_x], POLE_X + 16
        mov byte [on_ground], 1
        mov word [mario_vx], MAX_WALK
        jmp .draw
        ; ---- phase 1: walk to the castle door ----
.walk:
        cmp word [mario_x], DOOR_X
        jge .inside
        add word [mario_x], 2
        jmp .timer1
.inside:
        mov byte [mario_hidden], 1
.timer1:
        call UpdateCamera
        call CountDown
        jnc .draw
        mov ax, [time_left]             ; bonus = time left x 50
        mov bx, 50
        mul bx
        mov [time_bonus], ax
        push ax
        call AddScore
        mov word [game_state], GS_COMPLETE
.draw:
        call DrawWorld
        popa
        ret

; ---------------------------------------------------------------------
; StateComplete - level complete screen with the time bonus
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StateComplete:
        pusha
        call ClearBlack
        BOX 40, 30, 240, 140
        TEXT 115, 45, txt_complete, COL_YELLOW
        TEXT 70, 72, txt_coins, COL_WHITE
        NUMBER 200, 72, coins, 2
        TEXT 70, 88, txt_timeleft, COL_WHITE
        NUMBER 140, 88, time_left, 3
        TEXT 164, 88, txt_times50, COL_WHITE
        NUMBER 206, 88, time_bonus, 5
        TEXT 70, 112, txt_final, COL_WHITE
        push word 200
        push word 112
        push word [score_lo]
        push word [score_hi]
        push word 6
        push word COL_YELLOW
        call DrawNumber
        TEXT 127, 148, txt_enter, COL_WHITE
        cmp byte [key_new+KEY_ENTER], 1
        jne .done
        mov word [game_state], GS_TITLE
.done:
        popa
        ret

; ---------------------------------------------------------------------
; StateGameOver - final score, Enter returns to the title
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StateGameOver:
        pusha
        call ClearBlack
        BOX 60, 40, 200, 120
        TEXT 133, 60, txt_gameover, COL_RED
        TEXT 127, 88, txt_final, COL_WHITE
        push word 142
        push word 102
        push word [score_lo]
        push word [score_hi]
        push word 6
        push word COL_YELLOW
        call DrawNumber
        TEXT 127, 135, txt_enter, COL_WHITE
        cmp byte [key_new+KEY_ENTER], 1
        jne .done
        mov word [game_state], GS_TITLE
.done:
        popa
        ret
