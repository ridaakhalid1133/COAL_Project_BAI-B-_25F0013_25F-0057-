; =====================================================================
; buffer.asm  -  Module 5: off-screen frame buffer (no flicker)
; A .COM program is given all free memory, so we use the 64 KB segment
; just above our own segment as the buffer.
; =====================================================================

; ---------------------------------------------------------------------
; InitBuffer - choose the buffer segment and check that it exists
; Inputs: none   Outputs: CF = 1 if memory is too small
; Changes: flags only
; ---------------------------------------------------------------------
InitBuffer:
        push ax
        mov ax, cs
        add ax, 1000h                   ; 1000h paragraphs = 64 KB higher
        mov [buf_seg], ax
        add ax, 1000h                   ; end of the buffer
        cmp [0002h], ax                 ; PSP word 2 = end of our memory
        jb .fail
        clc
        pop ax
        ret
.fail:
        stc
        pop ax
        ret

; ---------------------------------------------------------------------
; ClearBuffer - sky colour for 192 lines, black for the last 8
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ClearBuffer:
        pusha
        push es
        mov es, [buf_seg]
        xor di, di
        cld                             ; direction: forwards
        mov ax, COL_SKY * 257           ; same colour in AL and AH
        mov cx, SCREEN_W * MAP_H / 2    ; number of words
        rep stosw
        mov ax, COL_BLACK * 257
        mov cx, SCREEN_W * 8 / 2
        rep stosw
        pop es
        popa
        ret

; ---------------------------------------------------------------------
; FlipBuffer - copy the finished frame to video memory
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
FlipBuffer:
        pusha
        push ds
        push es
        mov ax, VIDEO_SEG
        mov es, ax                      ; destination = screen
        mov ds, [buf_seg]               ; source = buffer
        xor si, si
        xor di, di
        cld
        mov cx, SCREEN_W * SCREEN_H / 2
        rep movsw
        pop es
        pop ds
        popa
        ret
