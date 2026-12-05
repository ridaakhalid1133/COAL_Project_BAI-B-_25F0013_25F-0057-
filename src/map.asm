; =====================================================================
; map.asm  -  Module 3: level map access and tile drawing
; =====================================================================

; ---------------------------------------------------------------------
; ResetMap - copy the original level over the working level
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ResetMap:
        pusha
        push es
        push ds
        pop es                          ; ES = DS for the string move
        mov si, orig_map
        mov di, work_map
        mov cx, MAP_BYTES
        cld
        rep movsb
        pop es
        popa
        ret

; ---------------------------------------------------------------------
; GetTile - tile code at a pixel position of the world
; Inputs (stack): px, py   Outputs: AX = tile code (0 if outside map)
; Changes: AX
; ---------------------------------------------------------------------
GetTile:
        push bp
        mov bp, sp
        push bx
        push si
        mov si, [bp+6]                  ; px
        cmp si, LEVEL_W                 ; unsigned: negative is also outside
        jae .outside
        mov ax, [bp+4]                  ; py
        cmp ax, MAP_H
        jae .outside
        shr ax, 4                       ; row = py / 16
        shr si, 4                       ; column = px / 16
        mov bl, LEVEL_COLS
        mul bl                          ; AX = row * 60
        mov bx, ax
        mov al, [work_map+bx+si]        ; based-indexed addressing
        xor ah, ah
        jmp .done
.outside:
        xor ax, ax                      ; outside the map = sky
.done:
        pop si
        pop bx
        pop bp
        ret 4

; ---------------------------------------------------------------------
; SetTile - change one tile of the working map
; Inputs (stack): column, row, code   Outputs: none   Changes: none
; ---------------------------------------------------------------------
SetTile:
        push bp
        mov bp, sp
        pusha
        mov ax, [bp+6]                  ; row
        mov bl, LEVEL_COLS
        mul bl
        mov bx, ax
        mov si, [bp+8]                  ; column
        mov al, [bp+4]                  ; new code
        mov [work_map+bx+si], al
        popa
        pop bp
        ret 6

; ---------------------------------------------------------------------
; IsSolidAt - is the tile at this pixel solid?
; Inputs (stack): px, py   Outputs: CF = 1 if solid   Changes: flags
; ---------------------------------------------------------------------
IsSolidAt:
        push bp
        mov bp, sp
        push ax
        push word [bp+6]
        push word [bp+4]
        call GetTile
        cmp ax, T_GROUND                ; solid codes are 1 .. 10
        jb .no
        cmp ax, T_STAIR
        ja .no
        stc
        jmp .done
.no:
        clc
.done:
        pop ax
        pop bp
        ret 4

; ---------------------------------------------------------------------
; DrawTile - draw one 16x16 tile, clipped left and right
; Inputs (stack): screen x, screen y, code
; Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawTile:
        push bp
        mov bp, sp
        pusha
        push es
        mov bx, [bp+4]                  ; tile code
        cmp bx, T_SKY
        je .done
        cmp bx, T_COIN                  ; coin and pole are see-through
        je .coin
        cmp bx, T_POLE
        je .pole
        shl bx, 1                       ; word table index
        mov si, [tile_table+bx]
        mov ax, [bp+8]                  ; screen x
        mov cx, TILE_SIZE               ; bytes to copy per line
        cmp ax, 0
        jge .right
        add cx, ax                      ; cut off the left part
        sub si, ax                      ; (ax is negative)
        xor ax, ax
.right:
        mov dx, ax
        add dx, cx
        cmp dx, SCREEN_W
        jle .check
        mov cx, SCREEN_W                ; cut off the right part
        sub cx, ax
.check:
        cmp cx, 0
        jle .done
        mov bx, [bp+6]                  ; screen y
        mov di, bx
        shl di, 8
        shl bx, 6
        add di, bx
        add di, ax                      ; di = y*320 + x
        mov es, [buf_seg]
        cld
        mov dx, TILE_SIZE               ; 16 lines
.row:
        push cx
        push si
        push di
        rep movsb                       ; copy one line of the tile
        pop di
        pop si
        pop cx
        add si, TILE_SIZE
        add di, SCREEN_W
        dec dx
        jnz .row
        jmp .done
.coin:
        mov ax, spr_coin
        jmp .sprite
.pole:
        mov ax, spr_pole
.sprite:
        push word [bp+8]
        push word [bp+6]
        push ax
        push word 0
        call DrawSprite
.done:
        pop es
        popa
        pop bp
        ret 6

; ---------------------------------------------------------------------
; DrawMap - draw the 21 columns that can be seen by the camera
; Inputs: none (reads camera_x)   Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawMap:
        pusha
        mov si, [camera_x]
        shr si, 4                       ; first column = camera / 16
        mov di, [camera_x]
        and di, 15                      ; camera mod 16
        neg di                          ; first column starts at -(mod)
        mov cx, 21                      ; 20 columns + 1 partial
.column:
        cmp si, LEVEL_COLS
        jae .done
        mov dx, 1                       ; row 0 belongs to the HUD
.row:
        mov ax, dx
        mov bl, LEVEL_COLS
        mul bl                          ; (MUL byte does not touch DX)
        mov bx, ax
        mov al, [work_map+bx+si]
        xor ah, ah
        mov bx, dx
        shl bx, 4                       ; screen y = row * 16
        push di
        push bx
        push ax
        call DrawTile
        inc dx
        cmp dx, LEVEL_ROWS
        jb .row
        add di, TILE_SIZE
        inc si
        loop .column
.done:
        popa
        ret
