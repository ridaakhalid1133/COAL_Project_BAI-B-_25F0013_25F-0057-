; =====================================================================
; art.asm  -  Module 4: sprite bitmaps (original artwork)
; Each sprite: width, height, then one byte per pixel (colour number).
; The letters are colour constants from const.asm.  _ = transparent.
; =====================================================================

spr_small_stand:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,R,R,R,R,R,_,_,_,_,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,_,_,_
        db _,_,_,_,N,N,N,S,S,K,S,_,_,_,_,_
        db _,_,_,N,S,N,S,S,S,K,S,S,S,_,_,_
        db _,_,_,N,S,N,N,S,S,S,K,S,S,S,_,_
        db _,_,_,N,N,S,S,S,S,K,K,K,K,_,_,_
        db _,_,_,_,_,S,S,S,S,S,S,S,_,_,_,_
        db _,_,_,_,R,R,B,R,R,R,_,_,_,_,_,_
        db _,_,_,R,R,R,B,R,R,B,R,R,R,_,_,_
        db _,_,R,R,R,R,B,B,B,B,R,R,R,R,_,_
        db _,_,S,S,R,B,Y,B,B,Y,B,R,S,S,_,_
        db _,_,S,S,S,B,B,B,B,B,B,S,S,S,_,_
        db _,_,_,_,B,B,B,_,_,B,B,B,_,_,_,_
        db _,_,_,N,N,N,_,_,_,_,N,N,N,_,_,_
        db _,_,N,N,N,N,_,_,_,_,N,N,N,N,_,_

spr_small_run:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,R,R,R,R,R,_,_,_,_,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,_,_,_
        db _,_,_,_,N,N,N,S,S,K,S,_,_,_,_,_
        db _,_,_,N,S,N,S,S,S,K,S,S,S,_,_,_
        db _,_,_,N,S,N,N,S,S,S,K,S,S,S,_,_
        db _,_,_,N,N,S,S,S,S,K,K,K,K,_,_,_
        db _,_,_,_,_,S,S,S,S,S,S,S,_,_,_,_
        db _,_,_,_,R,R,B,R,R,_,_,_,_,_,_,_
        db _,_,_,R,R,R,B,R,R,B,R,R,S,S,_,_
        db _,_,S,S,R,R,B,B,B,B,R,R,S,S,_,_
        db _,_,S,S,B,B,Y,B,B,Y,B,B,_,_,_,_
        db _,_,_,_,B,B,B,B,B,B,B,B,N,N,_,_
        db _,_,B,B,B,B,B,_,B,B,B,B,N,N,_,_
        db _,_,N,N,_,_,_,_,_,_,_,N,N,_,_,_
        db _,_,N,N,N,_,_,_,_,_,_,_,_,_,_,_

spr_small_jump:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,S,S,_
        db _,_,_,_,_,R,R,R,R,R,_,_,_,S,S,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,R,R,_
        db _,_,_,_,N,N,N,S,S,K,S,_,_,R,R,_
        db _,_,_,N,S,N,S,S,S,K,S,S,S,R,R,_
        db _,_,_,N,S,N,N,S,S,S,K,S,S,S,R,_
        db _,_,_,N,N,S,S,S,S,K,K,K,K,R,_,_
        db _,_,_,_,_,S,S,S,S,S,S,S,R,_,_,_
        db _,_,R,R,R,R,B,R,R,R,B,R,_,_,_,_
        db _,R,R,R,R,R,B,R,R,R,B,B,_,_,N,_
        db S,S,R,R,R,R,B,B,B,B,B,B,_,_,N,_
        db S,S,S,_,B,Y,B,B,B,Y,B,B,B,N,N,_
        db _,S,_,N,B,B,B,B,B,B,B,B,B,N,N,_
        db _,_,N,N,B,B,B,B,B,B,B,B,B,N,N,_
        db _,N,N,N,B,B,B,B,_,_,_,_,_,_,_,_
        db _,N,_,_,_,_,_,_,_,_,_,_,_,_,_,_

spr_super_stand:
        db 16, 32                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,R,R,R,R,R,_,_,_,_,_
        db _,_,_,_,_,R,R,R,R,R,R,R,_,_,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,R,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,R,R,_
        db _,_,_,_,N,N,N,S,S,S,K,S,_,_,_,_
        db _,_,_,N,S,N,S,S,S,S,K,S,S,_,_,_
        db _,_,_,N,S,N,S,S,S,S,K,S,S,S,_,_
        db _,_,_,N,S,N,N,S,S,S,S,K,S,S,S,_
        db _,_,_,N,N,S,S,S,S,S,K,K,K,K,_,_
        db _,_,_,_,N,S,S,S,S,K,K,K,K,_,_,_
        db _,_,_,_,_,S,S,S,S,S,S,S,_,_,_,_
        db _,_,_,_,R,R,B,R,R,R,_,_,_,_,_,_
        db _,_,_,R,R,R,B,R,R,R,B,_,_,_,_,_
        db _,_,R,R,R,R,B,R,R,R,B,R,R,_,_,_
        db _,_,R,R,R,R,B,R,R,R,B,R,R,R,_,_
        db _,R,R,R,R,R,B,B,B,B,B,R,R,R,R,_
        db _,R,R,R,R,B,B,B,B,B,B,B,R,R,R,_
        db _,R,R,R,R,B,Y,B,B,B,Y,B,R,R,R,_
        db _,S,S,R,B,B,B,B,B,B,B,B,R,S,S,_
        db _,S,S,S,B,B,B,B,B,B,B,B,S,S,S,_
        db _,S,S,S,B,B,B,B,B,B,B,B,S,S,S,_
        db _,_,S,_,B,B,B,B,B,B,B,B,_,S,_,_
        db _,_,_,_,B,B,B,B,B,B,B,B,_,_,_,_
        db _,_,_,B,B,B,B,B,B,B,B,B,B,_,_,_
        db _,_,_,B,B,B,B,B,_,B,B,B,B,B,_,_
        db _,_,_,B,B,B,B,_,_,_,B,B,B,B,_,_
        db _,_,_,B,B,B,B,_,_,_,B,B,B,B,_,_
        db _,_,_,B,B,B,B,_,_,_,B,B,B,B,_,_
        db _,_,N,N,N,N,_,_,_,_,_,N,N,N,N,_
        db _,N,N,N,N,N,_,_,_,_,_,N,N,N,N,N
        db _,N,N,N,N,N,_,_,_,_,_,N,N,N,N,N

spr_super_run:
        db 16, 32                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,R,R,R,R,R,_,_,_,_,_
        db _,_,_,_,_,R,R,R,R,R,R,R,_,_,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,R,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,R,R,_
        db _,_,_,_,N,N,N,S,S,S,K,S,_,_,_,_
        db _,_,_,N,S,N,S,S,S,S,K,S,S,_,_,_
        db _,_,_,N,S,N,S,S,S,S,K,S,S,S,_,_
        db _,_,_,N,S,N,N,S,S,S,S,K,S,S,S,_
        db _,_,_,N,N,S,S,S,S,S,K,K,K,K,_,_
        db _,_,_,_,N,S,S,S,S,K,K,K,K,_,_,_
        db _,_,_,_,_,S,S,S,S,S,S,S,_,_,_,_
        db _,_,_,_,R,R,B,R,R,R,_,_,_,_,_,_
        db _,_,_,R,R,R,B,R,R,R,B,_,_,_,_,_
        db _,_,R,R,R,R,B,R,R,R,B,R,R,_,_,_
        db _,_,R,R,R,R,B,R,R,R,B,R,R,R,_,_
        db _,R,R,R,R,R,B,B,B,B,B,R,R,R,R,_
        db _,R,R,R,R,B,B,B,B,B,B,B,R,R,R,_
        db _,R,R,R,R,B,Y,B,B,B,Y,B,R,R,R,_
        db _,S,S,R,B,B,B,B,B,B,B,B,R,S,S,_
        db _,S,S,S,B,B,B,B,B,B,B,B,S,S,S,_
        db _,S,S,S,B,B,B,B,B,B,B,B,S,S,S,_
        db _,_,S,_,B,B,B,B,B,B,B,B,_,S,_,_
        db _,_,_,_,B,B,B,B,B,B,B,B,_,_,_,_
        db _,_,_,B,B,B,B,B,B,B,B,B,B,_,_,_
        db _,_,B,B,B,B,B,_,_,B,B,B,B,B,_,_
        db _,B,B,B,B,B,_,_,_,_,B,B,B,B,B,_
        db _,B,B,B,B,_,_,_,_,_,_,B,B,B,B,_
        db N,N,B,B,_,_,_,_,_,_,_,B,B,B,B,_
        db N,N,N,_,_,_,_,_,_,_,_,_,N,N,N,_
        db N,N,_,_,_,_,_,_,_,_,_,_,N,N,N,N
        db _,_,_,_,_,_,_,_,_,_,_,_,N,N,N,N

spr_super_jump:
        db 16, 32                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,R,R,R,R,R,_,_,_,_,_
        db _,_,_,_,_,R,R,R,R,R,R,R,_,_,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,R,_,_
        db _,_,_,_,R,R,R,R,R,R,R,R,R,R,R,_
        db _,_,_,_,N,N,N,S,S,S,K,S,_,_,_,_
        db _,_,_,N,S,N,S,S,S,S,K,S,S,_,_,_
        db _,_,_,N,S,N,S,S,S,S,K,S,S,S,_,_
        db _,_,_,N,S,N,N,S,S,S,S,K,S,S,S,_
        db _,_,_,N,N,S,S,S,S,S,K,K,K,K,_,_
        db _,_,_,_,N,S,S,S,S,K,K,K,K,_,_,_
        db _,_,_,_,_,S,S,S,S,S,S,S,_,_,_,_
        db _,_,_,_,R,R,B,R,R,R,_,_,_,S,S,_
        db _,_,_,R,R,R,B,R,R,R,B,_,_,S,S,_
        db _,_,R,R,R,R,B,R,R,R,B,R,R,R,R,_
        db _,R,R,R,R,R,B,R,R,R,B,R,R,R,_,_
        db R,R,R,R,R,R,B,B,B,B,B,R,R,_,_,_
        db R,R,R,R,R,B,B,B,B,B,B,B,_,_,_,_
        db S,S,R,R,B,B,Y,B,B,B,Y,B,_,_,_,_
        db S,S,S,B,B,B,B,B,B,B,B,B,_,_,_,_
        db S,S,S,B,B,B,B,B,B,B,B,B,B,_,_,_
        db _,S,_,B,B,B,B,B,B,B,B,B,B,_,_,_
        db _,_,_,B,B,B,B,B,B,B,B,B,B,B,_,_
        db _,_,_,B,B,B,B,B,B,B,B,B,B,B,N,N
        db _,_,_,B,B,B,B,B,_,B,B,B,B,B,N,N
        db _,_,B,B,B,B,B,_,_,_,_,B,B,B,N,N
        db _,_,B,B,B,B,_,_,_,_,_,_,_,_,N,N
        db _,N,N,B,B,_,_,_,_,_,_,_,_,_,_,_
        db _,N,N,N,_,_,_,_,_,_,_,_,_,_,_,_
        db N,N,N,_,_,_,_,_,_,_,_,_,_,_,_,_
        db N,N,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

spr_goomba:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,N,N,N,N,_,_,_,_,_,_
        db _,_,_,_,_,N,N,N,N,N,N,_,_,_,_,_
        db _,_,_,_,N,N,N,N,N,N,N,N,_,_,_,_
        db _,_,_,N,N,N,N,N,N,N,N,N,N,_,_,_
        db _,_,N,K,K,N,N,N,N,N,N,K,K,N,_,_
        db _,N,N,N,W,K,K,N,N,K,K,W,N,N,N,_
        db _,N,N,N,W,K,W,K,K,W,K,W,N,N,N,_
        db N,N,N,N,W,K,W,N,N,W,K,W,N,N,N,N
        db N,N,N,N,W,W,W,N,N,W,W,W,N,N,N,N
        db _,N,N,N,N,N,N,N,N,N,N,N,N,N,N,_
        db _,_,_,_,S,S,S,S,S,S,S,S,_,_,_,_
        db _,_,_,_,S,S,S,S,S,S,S,S,K,K,_,_
        db _,_,K,K,S,S,S,S,S,S,K,K,K,K,K,_
        db _,_,K,K,K,K,S,S,K,K,K,K,K,K,K,_
        db _,_,_,K,K,K,K,_,_,K,K,K,K,K,_,_

spr_goomba_flat:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,N,N,N,N,_,_,_,_,_,_
        db _,_,_,N,N,N,N,N,N,N,N,N,N,_,_,_
        db _,N,N,K,K,N,N,N,N,N,N,K,K,N,N,_
        db N,N,N,W,W,K,K,N,N,K,K,W,W,N,N,N
        db N,N,N,N,N,N,N,N,N,N,N,N,N,N,N,N
        db _,_,_,_,_,S,S,S,S,S,S,_,_,_,_,_
        db _,_,K,K,K,K,S,S,S,S,K,K,K,K,_,_
        db _,K,K,K,K,K,_,_,_,_,K,K,K,K,K,_

spr_koopa:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,S,S,_,_,_,_
        db _,_,_,_,_,_,_,_,_,S,S,S,S,_,_,_
        db _,_,_,_,_,_,_,_,S,W,W,S,S,S,_,_
        db _,_,_,_,_,_,_,_,S,W,K,S,S,S,_,_
        db _,_,_,_,_,_,_,_,S,W,K,S,S,S,_,_
        db _,_,_,_,_,_,_,_,S,S,S,S,S,S,S,_
        db _,_,_,_,G,G,G,G,_,S,S,S,S,S,_,_
        db _,_,_,G,L,L,G,G,G,_,S,S,_,_,_,_
        db _,_,G,L,L,L,L,G,G,G,S,S,_,_,_,_
        db _,G,G,L,L,G,G,L,L,G,S,S,_,_,_,_
        db _,G,G,G,G,G,G,L,L,G,S,S,_,_,_,_
        db _,G,L,L,G,G,G,G,G,G,S,S,_,_,_,_
        db _,W,W,W,W,W,W,W,W,W,S,S,_,_,_,_
        db _,_,S,S,S,S,S,S,S,S,S,_,_,_,_,_
        db _,_,O,O,O,O,_,_,O,O,O,O,_,_,_,_
        db _,O,O,O,O,O,_,_,O,O,O,O,O,_,_,_

spr_shell:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,G,G,G,G,G,G,_,_,_,_,_
        db _,_,_,G,G,L,L,G,G,L,L,G,G,_,_,_
        db _,_,G,L,L,L,L,G,G,L,L,L,L,G,_,_
        db _,G,G,L,L,L,L,G,G,L,L,L,L,G,G,_
        db _,G,G,G,L,L,G,G,G,G,L,L,G,G,G,_
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
        db G,G,G,G,L,L,G,G,G,G,L,L,G,G,G,G
        db W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W
        db W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W
        db _,K,S,S,S,S,S,S,S,S,S,S,S,S,K,_
        db _,_,S,S,S,K,S,S,S,S,K,S,S,S,_,_
        db _,_,_,S,S,S,S,S,S,S,S,S,S,_,_,_

spr_mushroom:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,R,R,R,R,_,_,_,_,_,_
        db _,_,_,_,R,R,R,R,W,W,R,R,_,_,_,_
        db _,_,_,R,R,R,R,W,W,W,W,R,R,_,_,_
        db _,_,W,W,R,R,R,W,W,W,W,R,R,R,_,_
        db _,W,W,W,W,R,R,R,W,W,R,R,R,R,R,_
        db _,W,W,W,W,R,R,R,R,R,R,R,W,W,R,_
        db R,W,W,W,W,R,R,R,R,R,R,W,W,W,W,R
        db R,R,W,W,R,R,R,R,R,R,R,W,W,W,W,R
        db R,R,R,R,R,R,R,R,R,R,R,R,W,W,R,R
        db R,R,R,S,S,S,S,S,S,S,S,S,S,R,R,R
        db _,_,_,_,S,S,K,S,S,K,S,S,_,_,_,_
        db _,_,_,S,S,S,K,S,S,K,S,S,S,_,_,_
        db _,_,_,S,S,S,S,S,S,S,S,S,S,_,_,_
        db _,_,_,S,S,S,S,S,S,S,S,S,S,_,_,_
        db _,_,_,_,S,S,S,S,S,S,S,S,_,_,_,_
        db _,_,_,_,_,S,S,S,S,S,S,_,_,_,_,_

spr_coin:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,Y,Y,Y,Y,_,_,_,_,_,_
        db _,_,_,_,_,Y,Y,Y,Y,Y,Y,_,_,_,_,_
        db _,_,_,_,Y,Y,O,O,O,O,Y,Y,_,_,_,_
        db _,_,_,_,Y,Y,O,W,Y,O,Y,Y,_,_,_,_
        db _,_,_,Y,Y,O,W,Y,Y,Y,O,Y,Y,_,_,_
        db _,_,_,Y,Y,O,W,Y,Y,Y,O,Y,Y,_,_,_
        db _,_,_,Y,Y,O,W,Y,Y,Y,O,Y,Y,_,_,_
        db _,_,_,Y,Y,O,W,Y,Y,Y,O,Y,Y,_,_,_
        db _,_,_,Y,Y,O,W,Y,Y,Y,O,Y,Y,_,_,_
        db _,_,_,Y,Y,O,W,Y,Y,Y,O,Y,Y,_,_,_
        db _,_,_,_,Y,Y,O,W,Y,O,Y,Y,_,_,_,_
        db _,_,_,_,Y,Y,O,O,O,O,Y,Y,_,_,_,_
        db _,_,_,_,_,Y,Y,Y,Y,Y,Y,_,_,_,_,_
        db _,_,_,_,_,_,Y,Y,Y,Y,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

spr_heart_full:
        db 8, 8                     ; width, height
        db _,_,_,_,_,_,_,_
        db _,R,R,_,_,R,R,_
        db R,R,R,R,R,R,R,R
        db R,W,R,R,R,R,R,R
        db R,R,R,R,R,R,R,R
        db _,R,R,R,R,R,R,_
        db _,_,R,R,R,R,_,_
        db _,_,_,R,R,_,_,_

spr_heart_empty:
        db 8, 8                     ; width, height
        db _,_,_,_,_,_,_,_
        db _,W,W,_,_,W,W,_
        db W,_,_,W,W,_,_,W
        db W,_,_,_,_,_,_,W
        db W,_,_,_,_,_,_,W
        db _,W,_,_,_,_,W,_
        db _,_,W,_,_,W,_,_
        db _,_,_,W,W,_,_,_
