; =====================================================================
; video.asm  -  Module 2: video mode, pixels and rectangles
; All drawing goes into the off-screen buffer (segment buf_seg).
; =====================================================================

; ---------------------------------------------------------------------
; SetVideoMode - switch to VGA mode 13h (320x200, 256 colours)
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
SetVideoMode:
        push ax
        mov ax, 0013h                   ; AH=00 set mode, AL=13h
        int 10h
        pop ax
        ret

; ---------------------------------------------------------------------
; SetTextMode - go back to 80x25 text mode
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
SetTextMode:
        push ax
        mov ax, 0003h
        int 10h
        pop ax
        ret

; ---------------------------------------------------------------------
; PutPixel - draw one pixel (ignored if outside the screen)
; Inputs (stack): x, y, colour   Outputs: none   Changes: none
; ---------------------------------------------------------------------
PutPixel:
        push bp
        mov bp, sp
        pusha
        push es
        mov ax, [bp+8]                  ; x
        cmp ax, SCREEN_W                ; unsigned test also rejects x < 0
        jae .done
        mov bx, [bp+6]                  ; y
        cmp bx, SCREEN_H
        jae .done
        mov di, bx                      ; offset = y*320 + x
        shl di, 8                       ;        = y*256 ...
        shl bx, 6                       ;        + y*64  ...
        add di, bx
        add di, ax                      ;        + x
        mov es, [buf_seg]
        mov al, [bp+4]                  ; colour
        mov [es:di], al
.done:
        pop es
        popa
        pop bp
        ret 6

; ---------------------------------------------------------------------
; FillRect - filled rectangle, clipped to the screen
; Inputs (stack): x, y, width, height, colour
; Outputs: none   Changes: none
; ---------------------------------------------------------------------
FillRect:
        push bp
        mov bp, sp
        pusha
        push es
        mov ax, [bp+12]                 ; x
        mov bx, [bp+10]                 ; y
        mov cx, [bp+8]                  ; width
        mov dx, [bp+6]                  ; height
        cmp ax, 0                       ; clip left edge
        jge .right
        add cx, ax
        xor ax, ax
.right:
        mov si, ax                      ; clip right edge
        add si, cx
        cmp si, SCREEN_W
        jle .top
        mov cx, SCREEN_W
        sub cx, ax
.top:
        cmp bx, 0                       ; clip top edge
        jge .bottom
        add dx, bx
        xor bx, bx
.bottom:
        mov si, bx                      ; clip bottom edge
        add si, dx
        cmp si, SCREEN_H
        jle .check
        mov dx, SCREEN_H
        sub dx, bx
.check:
        cmp cx, 0                       ; nothing left to draw?
        jle .done
        cmp dx, 0
        jle .done
        mov di, bx                      ; di = y*320 + x
        shl di, 8
        shl bx, 6
        add di, bx
        add di, ax
        mov es, [buf_seg]
        mov al, [bp+4]                  ; colour
        cld
.row:
        push cx
        push di
        rep stosb                       ; one line of the rectangle
        pop di
        pop cx
        add di, SCREEN_W                ; next line
        dec dx
        jnz .row
.done:
        pop es
        popa
        pop bp
        ret 10

; ---------------------------------------------------------------------
; DrawColourTest - shows every game colour as a rectangle
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawColourTest:
        pusha
        push word 0                     ; black background
        push word 0
        push word SCREEN_W
        push word SCREEN_H
        push word COL_BLACK
        call FillRect
        xor si, si                      ; colour number in the list
        mov bx, 20                      ; x position
.next:
        mov al, [test_colours+si]
        xor ah, ah
        push bx
        push word 60
        push word 20
        push word 80
        push ax
        call FillRect
        push bx                         ; one white pixel above each bar
        push word 55
        push word COL_WHITE
        call PutPixel
        add bx, 24
        inc si
        cmp si, 12
        jb .next
        push word 88
        push word 20
        push word txt_testname
        push word COL_WHITE
        call DrawText
        popa
        ret
