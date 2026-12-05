; =====================================================================
; collide.asm  -  Module 10: tile and rectangle collision
; Mario's hitbox is 12 pixels wide: x+2 .. x+13
; =====================================================================

; ---------------------------------------------------------------------
; MoveMarioX - move sideways and stop at walls and level edges
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
MoveMarioX:
        pusha
        mov ax, [mario_vx]              ; 8.8 speed
        add [mario_xf], al              ; add the fraction ...
        mov al, ah
        cbw                             ; sign extend (keeps carry flag)
        adc [mario_x], ax               ; ... then whole pixels + carry
        cmp word [mario_x], 0           ; left end of level
        jge .right_end
        mov word [mario_x], 0
        mov word [mario_vx], 0
.right_end:
        cmp word [mario_x], MARIO_MAX_X
        jle .walls
        mov word [mario_x], MARIO_MAX_X
        mov word [mario_vx], 0
.walls:
        cmp word [mario_vx], 0
        je .done
        jl .moving_left
        mov bx, [mario_x]
        add bx, 13                      ; right side of hitbox
        push bx
        push word [mario_y]
        push word [mario_h]
        call SideSolid
        jnc .done
        and bx, 0FFF0h                  ; left edge of the wall tile
        sub bx, 14                      ; stand just before it
        mov [mario_x], bx
        jmp .stop
.moving_left:
        mov bx, [mario_x]
        add bx, 2                       ; left side of hitbox
        push bx
        push word [mario_y]
        push word [mario_h]
        call SideSolid
        jnc .done
        or bx, 15                       ; last pixel of the wall tile
        dec bx                          ; x + 2 = bx + 1
        mov [mario_x], bx
.stop:
        mov word [mario_vx], 0
        mov byte [mario_xf], 0
.done:
        popa
        ret

; ---------------------------------------------------------------------
; SideSolid - test 3 points of one side (top, middle, bottom)
; Inputs (stack): px, top y, height   Outputs: CF = 1 if solid
; Changes: flags
; ---------------------------------------------------------------------
SideSolid:
        push bp
        mov bp, sp
        push ax
        push word [bp+8]                ; top point
        push word [bp+6]
        call IsSolidAt
        jc .done
        mov ax, [bp+6]                  ; middle point
        add ax, 15
        push word [bp+8]
        push ax
        call IsSolidAt
        jc .done
        mov ax, [bp+6]                  ; bottom point
        add ax, [bp+4]
        dec ax
        push word [bp+8]
        push ax
        call IsSolidAt
.done:
        pop ax
        pop bp
        ret 6

; ---------------------------------------------------------------------
; MoveMarioY - move up/down, head hits, landing
; Inputs: none   Outputs: none   Changes: none
; Uses: SI = left x, DI = right x, BX = y to test
; ---------------------------------------------------------------------
MoveMarioY:
        pusha
        mov ax, [mario_vy]
        add [mario_yf], al
        mov al, ah
        cbw
        adc [mario_y], ax
        mov si, [mario_x]
        add si, 2
        mov di, [mario_x]
        add di, 13
        cmp word [mario_vy], 0
        jge .falling
        ; ---- rising: check the head ----
        mov byte [on_ground], 0
        mov bx, [mario_y]
        push si
        push bx
        call IsSolidAt
        jc .head_hit
        push di
        push bx
        call IsSolidAt
        jnc .done
.head_hit:
        mov cx, [mario_x]               ; prefer the tile under the
        add cx, 8                       ; middle of the head
        push cx
        push bx
        call IsSolidAt
        jc .trigger
        mov cx, si
        push cx
        push bx
        call IsSolidAt
        jc .trigger
        mov cx, di
.trigger:
        mov ax, bx
        or ax, 15
        inc ax                          ; just below the block
        mov [mario_y], ax
        mov byte [mario_yf], 0
        mov word [mario_vy], 0
        shr cx, 4                       ; column
        shr bx, 4                       ; row
        push cx
        push bx
        call HitBlock
        jmp .done
        ; ---- falling or standing: check below the feet ----
.falling:
        mov bx, [mario_y]
        add bx, [mario_h]               ; first pixel below the feet
        push si
        push bx
        call IsSolidAt
        jc .land
        push di
        push bx
        call IsSolidAt
        jc .land
        mov byte [on_ground], 0
        jmp .done
.land:
        and bx, 0FFF0h                  ; top of that tile
        sub bx, [mario_h]
        mov [mario_y], bx
        mov byte [mario_yf], 0
        mov word [mario_vy], 0
        mov byte [on_ground], 1
        mov byte [jumping], 0
        mov word [stomp_chain], 0       ; chain ends on the ground
.done:
        popa
        ret

; ---------------------------------------------------------------------
; RectOverlap - do two rectangles overlap?
; Inputs (stack): x1, y1, w1, h1, x2, y2, w2, h2
; Outputs: CF = 1 if they overlap   Changes: flags
; ---------------------------------------------------------------------
RectOverlap:
        push bp
        mov bp, sp
        push ax
        mov ax, [bp+10]                 ; x2 + w2 must be > x1
        add ax, [bp+6]
        cmp ax, [bp+18]
        jle .no
        mov ax, [bp+18]                 ; x1 + w1 must be > x2
        add ax, [bp+14]
        cmp ax, [bp+10]
        jle .no
        mov ax, [bp+8]                  ; y2 + h2 must be > y1
        add ax, [bp+4]
        cmp ax, [bp+16]
        jle .no
        mov ax, [bp+16]                 ; y1 + h1 must be > y2
        add ax, [bp+12]
        cmp ax, [bp+8]
        jle .no
        stc
        jmp .done
.no:
        clc
.done:
        pop ax
        pop bp
        ret 16

; ---------------------------------------------------------------------
; MarioTouches - does Mario overlap this enemy or mushroom?
; Inputs (stack): record address   Outputs: CF   Changes: flags
; ---------------------------------------------------------------------
MarioTouches:
        push bp
        mov bp, sp
        push ax
        push si
        mov si, [bp+4]
        mov ax, [mario_x]
        add ax, 2
        push ax                         ; x1
        push word [mario_y]             ; y1
        push word 12                    ; w1
        push word [mario_h]             ; h1
        mov ax, [si+E_X]
        inc ax
        push ax                         ; x2
        push word [si+E_Y]              ; y2
        push word 14                    ; w2
        push word 16                    ; h2
        call RectOverlap
        pop si
        pop ax
        pop bp
        ret 2

; ---------------------------------------------------------------------
; IsStomp - stomp or side hit? (manual 5.6)
; Stomp = Mario moving down and his feet were above the enemy's middle
; Inputs (stack): record address   Outputs: CF = 1 stomp
; Changes: flags
; ---------------------------------------------------------------------
IsStomp:
        push bp
        mov bp, sp
        push ax
        push si
        mov si, [bp+4]
        cmp byte [falling_now], 1
        jne .no
        mov ax, [si+E_Y]
        add ax, 8
        cmp [prev_bottom], ax
        jge .no
        stc
        jmp .done
.no:
        clc
.done:
        pop si
        pop ax
        pop bp
        ret 2

; ---------------------------------------------------------------------
; TouchedTile - collect a coin or note the flag at one point of Mario
; Inputs (stack): px, py   Outputs: AL = 1 if it is the flag pole
; Changes: AX
; ---------------------------------------------------------------------
TouchedTile:
        push bp
        mov bp, sp
        push bx
        push cx
        push word [bp+6]
        push word [bp+4]
        call GetTile
        cmp ax, T_POLE
        je .pole
        cmp ax, T_COIN
        jne .nothing
        mov bx, [bp+6]
        shr bx, 4                       ; column
        mov cx, [bp+4]
        shr cx, 4                       ; row
        push bx
        push cx
        push word T_SKY
        call SetTile                    ; coin disappears
        call AddCoin
        push word 200
        call AddScore
.nothing:
        xor ax, ax
        jmp .done
.pole:
        mov ax, 1
.done:
        pop cx
        pop bx
        pop bp
        ret 4

; ---------------------------------------------------------------------
; CheckMarioTiles - test 6 points of Mario for coins and the flag
; Inputs: none   Outputs: AX = 1 if Mario touches the flag pole
; Changes: AX
; ---------------------------------------------------------------------
CheckMarioTiles:
        push bx
        push cx
        push dx
        push si
        push di
        xor di, di                      ; di = flag found
        mov si, [mario_x]
        add si, 2                       ; left
        mov dx, [mario_x]
        add dx, 13                      ; right
        mov bx, [mario_y]               ; top, then middle, then bottom
        mov cx, 3
.point:
        push si
        push bx
        call TouchedTile
        or di, ax
        push dx
        push bx
        call TouchedTile
        or di, ax
        cmp cx, 3
        jne .to_bottom
        add bx, 15                      ; middle
        jmp .next
.to_bottom:
        mov bx, [mario_y]
        add bx, [mario_h]
        dec bx
.next:
        loop .point
        mov ax, di
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        ret
