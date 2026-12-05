; =====================================================================
; SUPER MARIO ENGINE  -  COAL semester project
; mario.asm  -  Module 1: program entry, main loop, clean exit
; Build:  nasm -f bin -I src/ src/mario.asm -o MARIO.COM
; =====================================================================
        cpu 186                         ; allows PUSHA, PUSH imm, SHL n
        org 100h                        ; .COM programs start at 100h

%include "const.asm"

; ---------------------------------------------------------------------
; main - set everything up, run the frame loop, restore everything
; ---------------------------------------------------------------------
start:
        cld
        call InitBuffer
        jc no_memory
        call SetVideoMode
        call ResetLevel
        call InstallKeyboard
        call InstallTimer

main_loop:
        call WaitTick                   ; 1: fixed game speed
        call ReadKeys                   ; 2: keys of this frame
        call RunState                   ; 3..9: depends on game state
        cmp word [game_state], GS_EXIT
        je quit
        call FlipBuffer                 ; 10: show the finished frame
        jmp main_loop

quit:                                   ; the only way out of the game
        call RemoveTimer
        call RemoveKeyboard
        call SetTextMode
        mov ax, 4C00h                   ; DOS: end program
        int 21h

no_memory:
        mov dx, msg_nomem
        mov ah, 09h                     ; DOS: print string
        int 21h
        mov ax, 4C01h
        int 21h

; ---- code of the other modules ----
%include "video.asm"
%include "buffer.asm"
%include "map.asm"
%include "sprites.asm"
%include "camera.asm"
%include "keyboard.asm"
%include "timer.asm"
%include "player.asm"
%include "collide.asm"
%include "enemy.asm"
%include "items.asm"
%include "hud.asm"
%include "states.asm"
%include "winlose.asm"

; ---- data of all modules ----
%include "data.asm"
%include "level.asm"
%include "tiles.asm"
%include "art.asm"
%include "font.asm"
