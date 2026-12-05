; =====================================================================
; player.asm  -  Module 9: movement and physics of Mario
; Position = whole pixels (word) + fraction (byte). A single 8.8 word
; can only reach 255 pixels, and our level is 960 pixels wide.
; Velocity is a signed 8.8 word.
; =====================================================================

; ---------------------------------------------------------------------
; ResetMario - Small Mario at the start of the level
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ResetMario:
        mov word [mario_x], MARIO_START_X
        mov word [mario_y], MARIO_START_Y
        mov byte [mario_xf], 0
        mov byte [mario_yf], 0
        mov word [mario_vx], 0
        mov word [mario_vy], 0
        mov word [mario_h], 16
        mov byte [hp], 1
        mov byte [on_ground], 1
        mov byte [jumping], 0
        mov byte [facing], 0
        mov word [invuln_timer], 0
        mov word [stomp_chain], 0
        mov byte [death_request], 0
        mov byte [mario_hidden], 0
        ret

; ---------------------------------------------------------------------
; UpdateMario - one frame of player movement (step 3 of the frame)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
UpdateMario:
        push ax
        mov ax, [mario_y]               ; remember where the feet were
        add ax, [mario_h]
        dec ax
        mov [prev_bottom], ax
        call MarioWalk
        call MarioJump
        call MoveMarioX                 ; one axis at a time
        call MoveMarioY
        pop ax
        ret

; ---------------------------------------------------------------------
; MarioWalk - acceleration, braking, friction, walk and run limits
; Inputs: none   Outputs: none   Changes: none
; Uses: AX = new speed, BX = speed limit
; ---------------------------------------------------------------------
MarioWalk:
        push ax
        push bx
        mov bx, MAX_WALK
        cmp byte [key_state+KEY_LSHIFT], 1
        jne .direction
        mov bx, MAX_RUN
.direction:
        mov ax, [mario_vx]
        cmp byte [key_state+KEY_RIGHT], 1
        je .right
        cmp byte [key_state+KEY_LEFT], 1
        je .left
        ; ---- no key: friction pulls the speed towards zero ----
        cmp ax, 0
        je .store
        jl .friction_left
        sub ax, FRICTION
        jge .store
        xor ax, ax
        jmp .store
.friction_left:
        add ax, FRICTION
        jle .store
        xor ax, ax
        jmp .store
        ; ---- right key ----
.right:
        mov byte [facing], 0
        cmp ax, 0
        jge .right_acc
        add ax, BRAKE_ACC               ; was going left: brake
        jmp .store
.right_acc:
        add ax, WALK_ACC
        cmp ax, bx
        jle .store
        cmp [mario_vx], bx              ; was already faster (Shift let go)
        jle .right_limit
        mov ax, [mario_vx]
        sub ax, FRICTION                ; slow down gently
        jmp .store
.right_limit:
        mov ax, bx
        jmp .store
        ; ---- left key ----
.left:
        mov byte [facing], 1
        neg bx                          ; limit is negative going left
        cmp ax, 0
        jle .left_acc
        sub ax, BRAKE_ACC
        jmp .store
.left_acc:
        sub ax, WALK_ACC
        cmp ax, bx
        jge .store
        cmp [mario_vx], bx
        jge .left_limit
        mov ax, [mario_vx]
        add ax, FRICTION
        jmp .store
.left_limit:
        mov ax, bx
.store:
        mov [mario_vx], ax
        pop bx
        pop ax
        ret

; ---------------------------------------------------------------------
; MarioJump - gravity, jump start and variable jump height
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
MarioJump:
        push ax
        mov ax, [mario_vy]
        add ax, GRAVITY
        cmp ax, MAX_FALL                ; signed compare
        jle .jump
        mov ax, MAX_FALL
.jump:
        cmp byte [on_ground], 1         ; no double jump
        jne .cut
        cmp byte [key_new+KEY_SPACE], 1
        jne .cut
        mov ax, JUMP_SPEED
        mov byte [on_ground], 0
        mov byte [jumping], 1
.cut:
        cmp byte [jumping], 1
        jne .done
        cmp byte [key_state+KEY_SPACE], 1
        je .done                        ; still held: full jump
        cmp ax, JUMP_CUT
        jge .done
        mov ax, JUMP_CUT                ; released early: smaller jump
.done:
        mov [mario_vy], ax
        pop ax
        ret

; ---------------------------------------------------------------------
; BecomeSuper - mushroom collected while Small (feet stay in place)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
BecomeSuper:
        cmp byte [hp], 2
        je .done                        ; already Super
        mov byte [hp], 2
        mov word [mario_h], 32
        sub word [mario_y], 16          ; y_top = y_feet - height
.done:
        ret

; ---------------------------------------------------------------------
; HurtMario - Super becomes Small; Small dies
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
HurtMario:
        cmp byte [hp], 2
        jne .die
        mov byte [hp], 1
        mov word [mario_h], 16
        add word [mario_y], 16          ; keep the feet fixed
        mov word [invuln_timer], INVULN_TICKS
        ret
.die:
        mov byte [death_request], 1
        ret
