; =====================================================================
; items.asm  -  Module 12: blocks, coins and mushrooms
; =====================================================================

; ---------------------------------------------------------------------
; HitBlock - Mario's head hit a tile from below (manual 5.9)
; Inputs (stack): column, row   Outputs: none   Changes: none
; ---------------------------------------------------------------------
HitBlock:
        push bp
        mov bp, sp
        pusha
        mov bx, [bp+6]                  ; column
        mov dx, [bp+4]                  ; row
        mov si, bx
        shl si, 4                       ; pixel x of the block
        mov di, dx
        shl di, 4                       ; pixel y of the block
        push si
        push di
        call GetTile
        cmp ax, T_BRICK
        je .brick
        cmp ax, T_QCOIN
        je .coin
        cmp ax, T_QMUSH
        je .mushroom
        jmp .done
.brick:
        cmp byte [hp], 2                ; only Super Mario breaks it
        jne .done
        push bx
        push dx
        push word T_SKY
        call SetTile
        push word 50
        call AddScore
        jmp .done
.coin:
        push bx
        push dx
        push word T_EMPTY
        call SetTile
        call AddCoin
        push word 200
        call AddScore
        mov [pop_x], si                 ; show a coin jumping out
        sub di, 16
        mov [pop_y], di
        mov byte [pop_timer], 12
        jmp .done
.mushroom:
        push bx
        push dx
        push word T_EMPTY
        call SetTile
        sub di, 16                      ; on top of the block
        push si
        push di
        call SpawnMushroom
.done:
        popa
        pop bp
        ret 4

; ---------------------------------------------------------------------
; SpawnMushroom - put a mushroom into a free mushroom record
; Inputs (stack): world x, y   Outputs: none   Changes: none
; ---------------------------------------------------------------------
SpawnMushroom:
        push bp
        mov bp, sp
        pusha
        mov si, entities + ENEMY_COUNT * E_SIZE
        cmp byte [si+E_STATE], ST_WALK
        jne .use
        add si, E_SIZE                  ; first one busy: use second
.use:
        mov byte [si+E_TYPE], TYPE_MUSH
        mov byte [si+E_STATE], ST_WALK
        mov ax, [bp+6]
        mov [si+E_X], ax
        mov ax, [bp+4]
        mov [si+E_Y], ax
        mov word [si+E_VX], MUSH_SPEED  ; moves right
        mov word [si+E_VY], 0
        popa
        pop bp
        ret 4

; ---------------------------------------------------------------------
; UpdateItems - move mushrooms and the popping coin
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
UpdateItems:
        pusha
        mov si, entities + ENEMY_COUNT * E_SIZE
        mov cx, MUSH_COUNT
.next:
        cmp byte [si+E_STATE], ST_WALK
        jne .skip
        push si
        call MoveEntity
        mov ax, [si+E_X]
        sub ax, [camera_x]
        cmp ax, -16                     ; left the screen
        jle .remove
        cmp word [si+E_Y], MAP_H        ; fell into a pit
        jl .skip
.remove:
        mov byte [si+E_STATE], ST_DEAD
.skip:
        add si, E_SIZE
        loop .next
        cmp byte [pop_timer], 0
        je .done
        dec byte [pop_timer]
        sub word [pop_y], 2             ; coin rises
.done:
        popa
        ret

; ---------------------------------------------------------------------
; ResolveMushrooms - collect a mushroom: +1000 and become Super
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ResolveMushrooms:
        pusha
        mov si, entities + ENEMY_COUNT * E_SIZE
        mov cx, MUSH_COUNT
.next:
        cmp byte [si+E_STATE], ST_WALK
        jne .skip
        push si
        call MarioTouches
        jnc .skip
        mov byte [si+E_STATE], ST_DEAD
        push word 1000
        call AddScore
        call BecomeSuper
.skip:
        add si, E_SIZE
        loop .next
        popa
        ret
