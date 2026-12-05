; =====================================================================
; states.asm  -  Module 14: state machine, screens and menus
; =====================================================================

state_table:                            ; jump table, indexed by state
        dw StateTitle, StatePlaying, StatePaused, StateDying
        dw StateLifeLost, StateWinSeq, StateComplete, StateGameOver

; ---------------------------------------------------------------------
; RunState - call the handler of the current state
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
RunState:
        push bx
        mov bx, [game_state]
        shl bx, 1                       ; word table
        call [state_table+bx]           ; indirect call
        pop bx
        ret

; ---------------------------------------------------------------------
; StateTitle - menu with START GAME and EXIT
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StateTitle:
        pusha
        cmp byte [key_new+KEY_T], 1
        jne .keys
        xor byte [show_test], 1
.keys:
        cmp byte [show_test], 1
        jne .menu
        call DrawColourTest
        jmp .done
.menu:
        cmp byte [key_new+KEY_UP], 1
        jne .down
        mov byte [menu_choice], 0
.down:
        cmp byte [key_new+KEY_DOWN], 1
        jne .select
        mov byte [menu_choice], 1
.select:
        cmp byte [key_new+KEY_ESC], 1
        je .exit
        cmp byte [key_new+KEY_ENTER], 1
        jne .draw
        cmp byte [menu_choice], 1
        je .exit
        call NewGame
        mov word [game_state], GS_PLAYING
        jmp .draw
.exit:
        mov word [game_state], GS_EXIT
.draw:
        call DrawTitle
.done:
        popa
        ret

; ---------------------------------------------------------------------
; DrawBox - black box with a yellow border
; Inputs (stack): x, y, width, height   Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawBox:
        push bp
        mov bp, sp
        pusha
        mov ax, [bp+10]                 ; x
        mov bx, [bp+8]                  ; y
        mov cx, [bp+6]                  ; width
        mov dx, [bp+4]                  ; height
        push ax                         ; border
        push bx
        push cx
        push dx
        push word COL_YELLOW
        call FillRect
        add ax, 2                       ; inside
        add bx, 2
        sub cx, 4
        sub dx, 4
        push ax
        push bx
        push cx
        push dx
        push word COL_BLACK
        call FillRect
        popa
        pop bp
        ret 8

%macro BOX 4                            ; x, y, width, height
        push word %1
        push word %2
        push word %3
        push word %4
        call DrawBox
%endmacro

%macro SPRITE 3                         ; x, y, sprite
        push word %1
        push word %2
        push word %3
        push word 0
        call DrawSprite
%endmacro

; ---------------------------------------------------------------------
; DrawTitle - title screen
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawTitle:
        pusha
        call ClearBuffer
        xor bx, bx                      ; ground strip at the bottom
.ground:
        push bx
        push word 176
        push word T_GROUND
        call DrawTile
        add bx, 16
        cmp bx, SCREEN_W
        jb .ground
        BOX 80, 24, 160, 30
        TEXT 106, 35, txt_title, COL_YELLOW
        BOX 100, 70, 120, 48
        TEXT 134, 80, txt_start, COL_WHITE
        TEXT 134, 100, txt_exit, COL_WHITE
        mov ax, 80                      ; cursor beside the choice
        cmp byte [menu_choice], 0
        je .cursor
        mov ax, 100
.cursor:
        push word 118
        push ax
        push word txt_cursor
        push word COL_YELLOW
        call DrawText
        TEXT 112, 130, txt_team1, COL_BLACK
        TEXT 112, 142, txt_team2, COL_BLACK
        SPRITE 40, 160, spr_small_stand
        SPRITE 250, 160, spr_goomba
        SPRITE 274, 160, spr_koopa
        popa
        ret

; ---------------------------------------------------------------------
; StatePlaying - the frame order of manual 5.13
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StatePlaying:
        pusha
        cmp byte [key_new+KEY_ESC], 1
        jne .pause
        mov word [game_state], GS_TITLE
        jmp .draw
.pause:
        cmp byte [key_new+KEY_P], 1
        jne .debug1
        mov word [game_state], GS_PAUSED
        jmp .draw
.debug1:
        cmp byte [key_new+KEY_1], 1     ; debug key: 5 seconds left
        jne .debug2
        mov word [time_left], 5
.debug2:
        cmp byte [key_new+KEY_2], 1     ; debug key: 99 coins
        jne .update
        mov word [coins], 99
.update:
        call UpdateMario                ; 3
        call UpdateEnemies              ; 4
        call UpdateItems
        call ResolveEntities            ; 5
        call CheckMarioTiles            ;    coins and flag
        mov bx, ax                      ;    bx = 1 if flag touched
        call UpdateClock                ; 6
        ; ---- 7: death and flag ----
        xor ax, ax                      ; ax = 0: normal death
        cmp byte [death_request], 1
        je .die
        cmp word [mario_y], MAP_H
        jge .pit
        cmp word [time_left], 0
        je .die
        cmp bx, 1
        jne .camera
        call StartWin
        jmp .camera
.pit:
        mov ax, 1                       ; ax = 1: pit death
.die:
        push ax
        call StartDeath
        jmp .draw
.camera:
        call UpdateCamera               ; 8
.draw:
        call DrawWorld                  ; 9
        popa
        ret

; ---------------------------------------------------------------------
; StatePaused - frozen picture with PAUSED on it
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StatePaused:
        pusha
        cmp byte [key_new+KEY_P], 1
        jne .esc
        mov word [game_state], GS_PLAYING
.esc:
        cmp byte [key_new+KEY_ESC], 1
        jne .draw
        mov word [game_state], GS_TITLE
.draw:
        call DrawWorld
        BOX 76, 80, 168, 40
        TEXT 142, 88, txt_paused, COL_YELLOW
        TEXT 88, 104, txt_resume, COL_WHITE
        popa
        ret

; ---------------------------------------------------------------------
; DrawEntity - draw one enemy or mushroom if it is on screen
; Inputs (stack): record address   Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawEntity:
        push bp
        mov bp, sp
        pusha
        mov si, [bp+4]
        mov al, [si+E_STATE]
        cmp al, ST_WAIT
        je .done
        cmp al, ST_DEAD
        je .done
        mov bx, [si+E_X]
        sub bx, [camera_x]              ; screen x
        cmp bx, -16
        jle .done
        cmp bx, SCREEN_W
        jge .done
        xor dx, dx                      ; flags
        mov di, spr_mushroom
        cmp byte [si+E_TYPE], TYPE_MUSH
        je .draw
        mov di, spr_shell
        cmp al, ST_SHELL
        je .draw
        cmp al, ST_SLIDE
        je .draw
        mov di, spr_goomba_flat
        cmp al, ST_FLAT
        je .draw
        mov di, spr_goomba
        cmp byte [si+E_TYPE], TYPE_GOOMBA
        je .draw
        mov di, spr_koopa
        cmp word [si+E_VX], 0
        jge .draw
        mov dx, FLIP_X                  ; walking left
.draw:
        push bx
        push word [si+E_Y]
        push di
        push dx
        call DrawSprite
.done:
        popa
        pop bp
        ret 2

; ---------------------------------------------------------------------
; DrawMario - pick the pose and draw (blinks while invulnerable)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawMario:
        pusha
        cmp byte [mario_hidden], 1
        je .done
        cmp word [invuln_timer], 0
        je .pose
        test word [frame_count], 1      ; draw on alternate frames only
        jnz .done
.pose:
        mov bx, 0                       ; 0 stand, 2 run, 4 jump
        cmp byte [on_ground], 1
        je .ground
        mov bx, 4
        jmp .form
.ground:
        cmp word [mario_vx], 0
        je .form
        test word [frame_count], 4      ; walking animation
        jz .form
        mov bx, 2
.form:
        cmp word [mario_h], 32
        jne .pick
        add bx, 6                       ; Super sprites
.pick:
        mov si, [mario_sprites+bx]
        mov ax, [mario_x]
        sub ax, [camera_x]
        xor dx, dx
        mov dl, [facing]                ; 1 = FLIP_X
        push ax
        push word [mario_y]
        push si
        push dx
        call DrawSprite
.done:
        popa
        ret

mario_sprites:
        dw spr_small_stand, spr_small_run, spr_small_jump
        dw spr_super_stand, spr_super_run, spr_super_jump

; ---------------------------------------------------------------------
; DrawScenery - castle at the end and the flag on the pole
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
%macro WORLDRECT 5                      ; world x, y, width, height, col
        mov ax, %1
        sub ax, [camera_x]
        push ax
        push word %2
        push word %3
        push word %4
        push word %5
        call FillRect
%endmacro

DrawScenery:
        pusha
        WORLDRECT 896, 112, 64, 48, N           ; castle wall
        WORLDRECT 896, 104, 12, 8, N            ; battlements
        WORLDRECT 922, 104, 12, 8, N
        WORLDRECT 948, 104, 12, 8, N
        WORLDRECT 920, 136, 16, 24, K           ; door
        WORLDRECT 904, 120, 8, 8, K             ; windows
        WORLDRECT 944, 120, 8, 8, K
        WORLDRECT 857, 34, 14, 4, R             ; flag cloth
        WORLDRECT 861, 38, 10, 4, R
        WORLDRECT 865, 42, 6, 4, R
        popa
        ret

; ---------------------------------------------------------------------
; DrawWorld - build the whole game picture in the buffer
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawWorld:
        pusha
        call ClearBuffer
        call DrawScenery
        call DrawMap
        mov si, entities
        mov cx, ENTITY_COUNT
.entity:
        push si
        call DrawEntity
        add si, E_SIZE
        loop .entity
        cmp byte [pop_timer], 0
        je .mario
        mov ax, [pop_x]
        sub ax, [camera_x]
        push ax
        push word [pop_y]
        push word spr_coin
        push word 0
        call DrawSprite
.mario:
        call DrawMario
        call DrawHUD
        popa
        ret
