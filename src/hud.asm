; =====================================================================
; hud.asm  -  Module 13: score, coins, lives, text and the HUD
; =====================================================================

; ---------------------------------------------------------------------
; AddScore - 32-bit addition, never above 999999
; Inputs (stack): points   Outputs: none   Changes: none
; ---------------------------------------------------------------------
AddScore:
        push bp
        mov bp, sp
        push ax
        mov ax, [bp+4]
        add [score_lo], ax              ; low word
        adc word [score_hi], 0          ; carry into high word
        cmp word [score_hi], MAX_SCORE_HI
        jb .done
        ja .clamp
        cmp word [score_lo], MAX_SCORE_LO
        jbe .done
.clamp:
        mov word [score_hi], MAX_SCORE_HI
        mov word [score_lo], MAX_SCORE_LO
.done:
        pop ax
        pop bp
        ret 2

; ---------------------------------------------------------------------
; AddCoin - count a coin; 100 coins give one life
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
AddCoin:
        inc word [coins]
        cmp word [coins], 100
        jb .done
        mov word [coins], 0
        call AddLife
.done:
        ret

; ---------------------------------------------------------------------
; AddLife - one more life, maximum 99
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
AddLife:
        cmp word [lives], MAX_LIVES
        jae .done
        inc word [lives]
.done:
        ret

; ---------------------------------------------------------------------
; DrawChar - draw one 5x7 letter from our font
; Inputs (stack): x, y, character, colour   Outputs: none
; Changes: none
; ---------------------------------------------------------------------
DrawChar:
        push bp
        mov bp, sp
        pusha
        push es
        mov es, [buf_seg]
        mov ax, [bp+6]                  ; character code
        xor ah, ah
        sub ax, 32                      ; font starts at space
        mov si, ax
        shl ax, 3
        sub ax, si                      ; AX = index * 7
        mov si, ax
        add si, font_data
        mov bx, [bp+8]                  ; y
        mov di, bx
        shl di, 8
        shl bx, 6
        add di, bx
        add di, [bp+10]                 ; + x
        mov dl, [bp+4]                  ; colour
        mov bx, 7                       ; 7 rows
.row:
        mov al, [si]
        shl al, 3                       ; bit 4 moves to bit 7
        mov cx, 5
.column:
        shl al, 1                       ; next pixel into carry
        jnc .blank
        mov [es:di], dl
.blank:
        inc di
        loop .column
        add di, SCREEN_W - 5
        inc si
        dec bx
        jnz .row
        pop es
        popa
        pop bp
        ret 8

; ---------------------------------------------------------------------
; DrawText - draw a zero terminated string
; Inputs (stack): x, y, string address, colour   Outputs: none
; Changes: none
; ---------------------------------------------------------------------
DrawText:
        push bp
        mov bp, sp
        pusha
        mov si, [bp+6]
        mov bx, [bp+10]                 ; x
.next:
        mov al, [si]
        cmp al, 0
        je .done
        xor ah, ah
        push bx
        push word [bp+8]
        push ax
        push word [bp+4]
        call DrawChar
        add bx, 6                       ; next letter position
        inc si
        jmp .next
.done:
        popa
        pop bp
        ret 8

; ---------------------------------------------------------------------
; DrawNumber - 32-bit number with a fixed number of digits
; Divide by 10 again and again, push remainders, pop in reverse order.
; Inputs (stack): x, y, low word, high word, digits, colour
; Outputs: none   Changes: none
; ---------------------------------------------------------------------
DrawNumber:
        push bp
        mov bp, sp
        pusha
        mov si, [bp+10]                 ; low word
        mov di, [bp+8]                  ; high word
        mov cx, [bp+6]                  ; number of digits
        mov bx, 10
.divide:
        mov ax, di                      ; divide the high word first
        xor dx, dx
        div bx
        mov di, ax
        mov ax, si                      ; remainder stays in DX
        div bx
        mov si, ax
        push dx                         ; digit 0..9
        loop .divide
        mov cx, [bp+6]
        mov bx, [bp+14]                 ; x
.show:
        pop ax
        add al, '0'
        push bx
        push word [bp+12]
        push ax
        push word [bp+4]
        call DrawChar
        add bx, 6
        loop .show
        popa
        pop bp
        ret 12

; ---------------------------------------------------------------------
; DrawHUD - top strip: score, coins, world, time, lives, hearts
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
%macro TEXT 4                           ; x, y, string, colour
        push word %1
        push word %2
        push word %3
        push word %4
        call DrawText
%endmacro

%macro NUMBER 4                         ; x, y, variable, digits
        push word %1
        push word %2
        push word [%3]
        push word 0
        push word %4
        push word COL_WHITE
        call DrawNumber
%endmacro

DrawHUD:
        pusha
        TEXT 8,   1, txt_score, COL_WHITE
        push word 8                     ; score is 32-bit, 6 digits
        push word 9
        push word [score_lo]
        push word [score_hi]
        push word 6
        push word COL_WHITE
        call DrawNumber
        TEXT 62,  1, txt_coins, COL_WHITE
        TEXT 62,  9, txt_x, COL_YELLOW
        NUMBER 68, 9, coins, 2
        TEXT 116, 1, txt_world, COL_WHITE
        TEXT 122, 9, txt_11, COL_WHITE
        TEXT 170, 1, txt_time, COL_WHITE
        NUMBER 173, 9, time_left, 3
        TEXT 216, 1, txt_lives, COL_WHITE
        TEXT 219, 9, txt_x, COL_WHITE
        NUMBER 225, 9, lives, 2
        TEXT 266, 1, txt_hp, COL_WHITE
        mov ax, spr_heart_empty         ; first heart
        cmp byte [hp], 1
        jb .first
        mov ax, spr_heart_full
.first:
        push word 272
        push word 8
        push ax
        push word 0
        call DrawSprite
        mov ax, spr_heart_empty         ; second heart
        cmp byte [hp], 2
        jb .second
        mov ax, spr_heart_full
.second:
        push word 283
        push word 8
        push ax
        push word 0
        call DrawSprite
        popa
        ret
