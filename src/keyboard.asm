; =====================================================================
; keyboard.asm  -  Module 7: our own INT 09h keyboard handler
; =====================================================================

; ---------------------------------------------------------------------
; KeyboardISR - runs on every key press and release
; Reads port 60h. Bit 7 set = release. E0h prefix is ignored.
; Changes: none (all used registers are restored)
; ---------------------------------------------------------------------
KeyboardISR:
        push ax
        push bx
        in al, 60h                      ; read the scan code
        cmp al, 0E0h                    ; extended prefix of arrow keys
        je .eoi
        mov bl, al
        and bx, 007Fh                   ; key number 0..127
        test al, 80h
        jnz .release
        cmp byte [cs:key_state+bx], 0   ; already held (auto repeat)?
        jne .eoi
        mov byte [cs:key_state+bx], 1
        mov byte [cs:key_hit+bx], 1     ; remember the new press
        jmp .eoi
.release:
        mov byte [cs:key_state+bx], 0
.eoi:
        mov al, 20h
        out 20h, al                     ; end of interrupt to the PIC
        pop bx
        pop ax
        iret

; ---------------------------------------------------------------------
; InstallKeyboard - save the old INT 09h vector and set ours
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
InstallKeyboard:
        pusha
        push es
        mov ax, 3509h                   ; DOS: get vector 09h -> ES:BX
        int 21h
        mov [old_kb_isr], bx
        mov [old_kb_isr+2], es
        mov dx, KeyboardISR             ; DS:DX = new handler
        mov ax, 2509h                   ; DOS: set vector 09h
        int 21h
        pop es
        popa
        ret

; ---------------------------------------------------------------------
; RemoveKeyboard - put the old keyboard handler back
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
RemoveKeyboard:
        pusha
        push ds
        lds dx, [old_kb_isr]            ; DS:DX = old handler
        mov ax, 2509h
        int 21h
        pop ds
        popa
        ret

; ---------------------------------------------------------------------
; ReadKeys - take this frame's new key presses (step 2 of the frame)
; Copies key_hit to key_new and clears key_hit.
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
ReadKeys:
        pusha
        push es
        push ds
        pop es
        cli                             ; no key interrupt while copying
        mov si, key_hit
        mov di, key_new
        mov cx, 128
        cld
        rep movsb
        mov di, key_hit
        mov cx, 128
        xor al, al
        rep stosb
        sti
        pop es
        popa
        ret
