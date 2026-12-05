; =====================================================================
; sprites.asm  -  Module 4: sprite drawing
; Sprite format: width byte, height byte, then pixels row by row.
; Colour 0 is transparent. Works partly off screen on all four sides.
; =====================================================================

; ---------------------------------------------------------------------
; DrawSprite - draw a sprite into the buffer
; Inputs (stack): x, y, sprite address, flags (FLIP_X = mirrored)
; Outputs: none   Changes: none
; Locals: [bp-2] = width, [bp-4] = height
; ---------------------------------------------------------------------
DrawSprite:
        push bp
        mov bp, sp
        sub sp, 4                       ; space for two local variables
        pusha
        push es
        mov es, [buf_seg]
        mov si, [bp+6]                  ; sprite address
        xor ax, ax
        mov al, [si]
        mov [bp-2], ax                  ; width
        mov al, [si+1]
        mov [bp-4], ax                  ; height
        add si, 2                       ; si -> first pixel row
        xor dx, dx                      ; dx = row inside the sprite
.row:
        mov ax, [bp+8]                  ; screen y of this row
        add ax, dx
        cmp ax, SCREEN_H                ; above or below the screen?
        jae .next_row
        mov di, ax                      ; di = screen y * 320
        shl di, 8
        shl ax, 6
        add di, ax
        xor cx, cx                      ; cx = column inside the sprite
.column:
        mov ax, [bp+10]                 ; screen x of this pixel
        add ax, cx
        cmp ax, SCREEN_W                ; left or right of the screen?
        jae .next_column
        mov bx, cx                      ; bx = column to read
        test word [bp+4], FLIP_X
        jz .read
        mov bx, [bp-2]                  ; mirrored: read from the right
        dec bx
        sub bx, cx
.read:
        mov al, [si+bx]
        cmp al, 0                       ; transparent pixel
        je .next_column
        mov bx, [bp+10]
        add bx, cx
        mov [es:di+bx], al
.next_column:
        inc cx
        cmp cx, [bp-2]
        jb .column
.next_row:
        add si, [bp-2]                  ; next row of the bitmap
        inc dx
        cmp dx, [bp-4]
        jb .row
        pop es
        popa
        mov sp, bp                      ; remove locals
        pop bp
        ret 8
