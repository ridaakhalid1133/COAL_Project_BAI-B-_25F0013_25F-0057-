; =====================================================================
; camera.asm  -  Module 6: scrolling camera (rules of manual 5.3)
; screen_x = world_x - camera_x
; =====================================================================

; ---------------------------------------------------------------------
; UpdateCamera - follow Mario to the right only, never go back
; Inputs: none   Outputs: none   Changes: none
; ---------------------------------------------------------------------
UpdateCamera:
        push ax
        mov ax, [mario_x]
        sub ax, [camera_x]              ; Mario's screen x
        cmp ax, CAMERA_FOLLOW
        jle .left_wall                  ; not past the middle: no scroll
        mov ax, [mario_x]
        sub ax, CAMERA_FOLLOW           ; new camera position
        cmp ax, CAMERA_MAX
        jle .no_back
        mov ax, CAMERA_MAX              ; stop at the end of the level
.no_back:
        cmp ax, [camera_x]
        jle .left_wall                  ; never decrease
        mov [camera_x], ax
.left_wall:
        mov ax, [camera_x]
        cmp [mario_x], ax               ; Mario left of the screen?
        jge .done
        mov [mario_x], ax               ; invisible wall
        mov word [mario_vx], 0
        mov byte [mario_xf], 0
.done:
        pop ax
        ret
