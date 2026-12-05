; =====================================================================
; enemy.asm  -  Module 11: Goombas, Koopas and shells
; All records live in 'entities'; SI points to the current record.
; =====================================================================

; ---------------------------------------------------------------------
; ResetEnemies - clear all records and place enemies at start points
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ResetEnemies:
        pusha
        push es
        push ds
        pop es
        mov di, entities
        mov cx, ENTITY_COUNT * E_SIZE
        xor al, al
        cld
        rep stosb                       ; mushrooms become ST_WAIT too
        mov si, entities
        mov bx, enemy_start
        mov cx, ENEMY_COUNT
.next:
        mov al, [bx]
        mov [si+E_TYPE], al
        xor ax, ax
        mov al, [bx+1]                  ; column
        shl ax, 4
        mov [si+E_X], ax
        xor ax, ax
        mov al, [bx+2]                  ; row
        shl ax, 4
        mov [si+E_Y], ax
        add bx, 3
        add si, E_SIZE
        loop .next
        pop es
        popa
        ret

; ---------------------------------------------------------------------
; CountActive - how many enemies are awake
; Inputs: none   Outputs: AX = count   Changes: AX
; ---------------------------------------------------------------------
CountActive:
        push cx
        push si
        xor ax, ax
        mov si, entities
        mov cx, ENEMY_COUNT
.next:
        cmp byte [si+E_STATE], ST_WAIT
        je .skip
        cmp byte [si+E_STATE], ST_DEAD
        je .skip
        inc ax
.skip:
        add si, E_SIZE
        loop .next
        pop si
        pop cx
        ret

; ---------------------------------------------------------------------
; UpdateEnemies - move every enemy, then enemy-to-enemy collisions
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
UpdateEnemies:
        pusha
        mov si, entities
        mov cx, ENEMY_COUNT
.next:
        push si
        call UpdateOneEnemy
        add si, E_SIZE
        loop .next
        call EnemyCollisions
        popa
        ret

; ---------------------------------------------------------------------
; UpdateOneEnemy - activation, timers, movement and removal
; Inputs (stack): record address   Outputs: none   Changes: none
; ---------------------------------------------------------------------
UpdateOneEnemy:
        push bp
        mov bp, sp
        pusha
        mov si, [bp+4]
        mov bx, [si+E_X]
        sub bx, [camera_x]              ; bx = screen x
        cmp byte [si+E_STATE], ST_DEAD
        je .done
        cmp byte [si+E_STATE], ST_WAIT
        jne .awake
        ; ---- wake up when within one tile of the screen ----
        cmp bx, SCREEN_W + TILE_SIZE
        jge .done
        call CountActive
        cmp ax, MAX_ACTIVE
        jae .done
        mov byte [si+E_STATE], ST_WALK
        mov word [si+E_VX], -GOOMBA_SPEED       ; start walking left
        cmp byte [si+E_TYPE], TYPE_KOOPA
        jne .done
        mov word [si+E_VX], -KOOPA_SPEED
        jmp .done
.awake:
        cmp bx, -32                     ; far behind the camera
        jl .remove
        cmp byte [si+E_TIMER], 0
        je .check_flat
        dec byte [si+E_TIMER]
.check_flat:
        cmp byte [si+E_STATE], ST_FLAT
        jne .move
        cmp byte [si+E_TIMER], 0        ; flat goomba vanishes after 1 s
        je .remove
        jmp .done
.move:
        push si
        call MoveEntity
        cmp word [si+E_Y], MAP_H        ; fell out of the map
        jge .remove
        ; ---- a walking Koopa turns at the edge of a platform ----
        cmp byte [si+E_TYPE], TYPE_KOOPA
        jne .done
        cmp byte [si+E_STATE], ST_WALK
        jne .done
        cmp byte [si+E_GROUND], 1
        jne .done
        mov ax, [si+E_X]
        cmp word [si+E_VX], 0
        jl .edge
        add ax, 15
.edge:
        mov bx, [si+E_Y]
        add bx, 16
        push ax
        push bx
        call IsSolidAt
        jc .done
        neg word [si+E_VX]
        jmp .done
.remove:
        mov byte [si+E_STATE], ST_DEAD
.done:
        popa
        pop bp
        ret 2

; ---------------------------------------------------------------------
; MoveEntity - gravity, walls and floor (enemies, shells, mushrooms)
; Inputs (stack): record address   Outputs: none   Changes: none
; ---------------------------------------------------------------------
MoveEntity:
        push bp
        mov bp, sp
        pusha
        mov si, [bp+4]
        add word [si+E_VY], GRAVITY
        cmp word [si+E_VY], MAX_FALL
        jle .move_x
        mov word [si+E_VY], MAX_FALL
.move_x:
        mov ax, [si+E_VX]               ; 24-bit add: fraction then whole
        add [si+E_XF], al
        mov al, ah
        cbw
        adc [si+E_X], ax
        cmp word [si+E_X], 0            ; level edges
        jge .right_end
        mov word [si+E_X], 0
        neg word [si+E_VX]
.right_end:
        cmp word [si+E_X], LEVEL_W - 16
        jle .walls
        mov word [si+E_X], LEVEL_W - 16
        neg word [si+E_VX]
.walls:
        cmp word [si+E_VX], 0
        je .move_y
        mov bx, [si+E_X]                ; bx = leading side
        jl .side
        add bx, 15
.side:
        mov ax, [si+E_Y]
        add ax, 2
        push bx
        push ax
        call IsSolidAt
        jc .wall
        add ax, 11                      ; y + 13
        push bx
        push ax
        call IsSolidAt
        jnc .move_y
.wall:
        cmp word [si+E_VX], 0
        jl .wall_left
        and bx, 0FFF0h
        sub bx, 16
        jmp .turn
.wall_left:
        or bx, 15
        inc bx
.turn:
        mov [si+E_X], bx
        neg word [si+E_VX]
.move_y:
        mov ax, [si+E_VY]
        add [si+E_YF], al
        mov al, ah
        cbw
        adc [si+E_Y], ax
        mov byte [si+E_GROUND], 0
        cmp word [si+E_VY], 0
        jl .done
        mov bx, [si+E_Y]
        add bx, 16                      ; pixel below the feet
        mov ax, [si+E_X]
        add ax, 3
        push ax
        push bx
        call IsSolidAt
        jc .land
        add ax, 9                       ; x + 12
        push ax
        push bx
        call IsSolidAt
        jnc .done
.land:
        and bx, 0FFF0h
        sub bx, 16
        mov [si+E_Y], bx
        mov byte [si+E_YF], 0
        mov word [si+E_VY], 0
        mov byte [si+E_GROUND], 1
.done:
        popa
        pop bp
        ret 2

; ---------------------------------------------------------------------
; EntitiesTouch - rectangle test between two records
; Inputs (stack): record A, record B   Outputs: CF   Changes: flags
; ---------------------------------------------------------------------
EntitiesTouch:
        push bp
        mov bp, sp
        push si
        push di
        mov si, [bp+6]
        mov di, [bp+4]
        push word [si+E_X]
        push word [si+E_Y]
        push word 16
        push word 16
        push word [di+E_X]
        push word [di+E_Y]
        push word 16
        push word 16
        call RectOverlap
        pop di
        pop si
        pop bp
        ret 4

; ---------------------------------------------------------------------
; EnemyCollisions - sliding shells kill, walkers turn around
; Inputs: none   Outputs: none   Changes: none
; Uses: SI = first enemy, DI = other enemy
; ---------------------------------------------------------------------
EnemyCollisions:
        pusha
        mov si, entities
        mov cx, ENEMY_COUNT
.outer:
        mov di, entities
        mov dx, ENEMY_COUNT
.inner:
        cmp si, di
        je .next
        mov al, [si+E_STATE]
        cmp al, ST_SLIDE
        je .shell
        cmp al, ST_WALK
        jne .next
        ; ---- a walker turns away from a walker or a still shell ----
        cmp byte [di+E_STATE], ST_WALK
        je .bump
        cmp byte [di+E_STATE], ST_SHELL
        jne .next
.bump:
        push si
        push di
        call EntitiesTouch
        jnc .next
        mov ax, [si+E_VX]
        cmp ax, 0
        jge .positive
        neg ax                          ; ax = speed without sign
.positive:
        mov bx, [si+E_X]
        cmp bx, [di+E_X]
        jg .set
        neg ax                          ; I am on the left: go left
.set:
        mov [si+E_VX], ax
        jmp .next
        ; ---- sliding shell removes whatever it touches ----
.shell:
        mov al, [di+E_STATE]
        cmp al, ST_WALK
        je .hit
        cmp al, ST_SHELL
        je .hit
        cmp al, ST_SLIDE
        jne .next
.hit:
        push si
        push di
        call EntitiesTouch
        jnc .next
        mov byte [di+E_STATE], ST_DEAD
        push word 500
        call AddScore
.next:
        add di, E_SIZE
        dec dx
        jnz .inner
        add si, E_SIZE
        dec cx
        jnz .outer
        popa
        ret

; ---------------------------------------------------------------------
; StompScore - points for the next stomp in the chain (11th+ = 1-UP)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
StompScore:
        push bx
        mov bx, [stomp_chain]
        inc word [stomp_chain]
        cmp bx, 10
        jae .one_up
        shl bx, 1                       ; word table
        push word [stomp_table+bx]
        call AddScore
        pop bx
        ret
.one_up:
        call AddLife
        pop bx
        ret

; ---------------------------------------------------------------------
; Bounce - Mario jumps off an enemy (higher if Space is held)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
Bounce:
        mov word [mario_vy], STOMP_BOUNCE
        mov byte [jumping], 0
        cmp byte [key_state+KEY_SPACE], 1
        jne .done
        mov word [mario_vy], JUMP_SPEED
        mov byte [jumping], 1
.done:
        mov byte [on_ground], 0
        ret

; ---------------------------------------------------------------------
; KickShell - send a standing shell away from Mario (+400)
; Inputs (stack): record address   Outputs: none   Changes: none
; ---------------------------------------------------------------------
KickShell:
        push bp
        mov bp, sp
        pusha
        mov si, [bp+4]
        mov byte [si+E_STATE], ST_SLIDE
        mov byte [si+E_TIMER], KICK_GRACE
        mov word [si+E_VX], SHELL_SPEED
        mov ax, [mario_x]
        cmp ax, [si+E_X]                ; Mario on the left: go right
        jle .score
        mov word [si+E_VX], -SHELL_SPEED
.score:
        push word 400
        call AddScore
        popa
        pop bp
        ret 2

; ---------------------------------------------------------------------
; ResolveOneEnemy - outcome of Mario touching one enemy (manual 5.6)
; Inputs (stack): record address   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ResolveOneEnemy:
        push bp
        mov bp, sp
        pusha
        mov si, [bp+4]
        mov al, [si+E_STATE]
        cmp al, ST_WALK
        je .test
        cmp al, ST_SHELL
        je .test
        cmp al, ST_SLIDE
        jne .done
.test:
        push si
        call MarioTouches
        jnc .done
        cmp byte [si+E_STATE], ST_SHELL
        jne .moving
        ; ---- standing shell: kick it ----
        cmp byte [si+E_TIMER], 0        ; just stomped: ignore a moment
        jne .done
        push si
        call IsStomp
        jnc .kick
        call Bounce
.kick:
        push si
        call KickShell
        jmp .done
        ; ---- walking enemy or sliding shell ----
.moving:
        push si
        call IsStomp
        jnc .side
        call StompScore
        call Bounce
        cmp byte [si+E_STATE], ST_SLIDE
        je .to_shell                    ; stomping stops a shell
        cmp byte [si+E_TYPE], TYPE_KOOPA
        je .to_shell
        mov byte [si+E_STATE], ST_FLAT  ; goomba
        mov byte [si+E_TIMER], FLAT_TICKS
        mov word [si+E_VX], 0
        jmp .done
.to_shell:
        mov byte [si+E_STATE], ST_SHELL
        mov byte [si+E_TIMER], KICK_GRACE
        mov word [si+E_VX], 0
        jmp .done
.side:
        cmp byte [si+E_STATE], ST_SLIDE
        jne .hurt
        cmp byte [si+E_TIMER], 0        ; kick grace: cannot hurt Mario
        jne .done
.hurt:
        cmp word [invuln_timer], 0
        jne .done
        cmp byte [death_request], 0
        jne .done
        call HurtMario
.done:
        popa
        pop bp
        ret 2

; ---------------------------------------------------------------------
; ResolveEntities - Mario against enemies and mushrooms (step 5)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ResolveEntities:
        pusha
        mov byte [falling_now], 0       ; remember direction BEFORE any
        cmp word [mario_vy], 0          ; bounce changes it
        jl .enemies
        cmp byte [on_ground], 1
        je .enemies
        mov byte [falling_now], 1
.enemies:
        mov si, entities
        mov cx, ENEMY_COUNT
.next:
        push si
        call ResolveOneEnemy
        add si, E_SIZE
        loop .next
        call ResolveMushrooms
        popa
        ret
