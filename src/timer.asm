; =====================================================================
; timer.asm  -  Module 8: timer interrupt, frame speed and game clock
; The timer chip is set to 30 interrupts per second.
; =====================================================================

; ---------------------------------------------------------------------
; TimerISR - count ticks, call the old BIOS handler at 18.2 Hz
; Changes: none
; ---------------------------------------------------------------------
TimerISR:
        push ax
        inc word [cs:ticks]
        add word [cs:bios_counter], PIT_DIVISOR
        jc .chain                       ; carry = one BIOS tick is due
        mov al, 20h
        out 20h, al                     ; end of interrupt
        pop ax
        iret
.chain:
        pop ax
        jmp far [cs:old_timer_isr]      ; old handler sends EOI and IRET

; ---------------------------------------------------------------------
; InstallTimer - hook INT 08h and speed the timer up to 30 Hz
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
InstallTimer:
        pusha
        push es
        mov ax, 3508h
        int 21h
        mov [old_timer_isr], bx
        mov [old_timer_isr+2], es
        mov dx, TimerISR
        mov ax, 2508h
        int 21h
        cli
        mov al, 36h                     ; channel 0, low then high byte
        out 43h, al
        mov ax, PIT_DIVISOR
        out 40h, al
        mov al, ah
        out 40h, al
        sti
        pop es
        popa
        ret

; ---------------------------------------------------------------------
; RemoveTimer - restore the normal rate and the old handler
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
RemoveTimer:
        pusha
        cli
        mov al, 36h
        out 43h, al
        xor al, al                      ; divisor 0 = 65536 = 18.2 Hz
        out 40h, al
        out 40h, al
        sti
        push ds
        lds dx, [old_timer_isr]
        mov ax, 2508h
        int 21h
        pop ds
        popa
        ret

; ---------------------------------------------------------------------
; WaitTick - wait for the next tick (this fixes the game speed)
; Inputs: none   Outputs: frame_ticks = ticks since last call
; Changes: none
; ---------------------------------------------------------------------
WaitTick:
        push ax
        push bx
.wait:
        mov ax, [ticks]
        cmp ax, [last_tick]
        je .wait
        mov bx, ax
        sub bx, [last_tick]
        mov [frame_ticks], bx
        mov [last_tick], ax
        inc word [frame_count]
        pop bx
        pop ax
        ret

; ---------------------------------------------------------------------
; UpdateClock - one game second per 30 ticks, count down invulnerability
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
UpdateClock:
        push ax
        mov ax, [frame_ticks]
        add [second_ticks], ax
.second:
        cmp word [second_ticks], TICKS_PER_SEC
        jb .invuln
        sub word [second_ticks], TICKS_PER_SEC
        cmp word [time_left], 0
        je .second
        dec word [time_left]
        jmp .second
.invuln:
        cmp [invuln_timer], ax          ; AX still = frame_ticks
        jbe .zero
        sub [invuln_timer], ax
        jmp .done
.zero:
        mov word [invuln_timer], 0
.done:
        pop ax
        ret
