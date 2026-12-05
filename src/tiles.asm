; =====================================================================
; tiles.asm  -  Module 3: tile bitmaps, 16 x 16
; Solid tiles (codes 1..10) are drawn row by row with REP MOVSB.
; Coin and flag pole have see-through pixels, so they are stored as sprites.
; =====================================================================

; table: tile code -> bitmap address (code 0 = sky, never drawn)
tile_table:
        dw 0, tile_ground, tile_brick, tile_qblock, tile_qblock, tile_empty
        dw tile_pipe_tl, tile_pipe_tr, tile_pipe_bl, tile_pipe_br, tile_stair

tile_ground:
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
        db L,L,N,N,L,L,N,N,L,L,N,N,L,L,N,N
        db N,N,N,K,N,O,N,N,N,N,N,N,N,N,N,N
        db N,O,N,K,N,N,N,N,N,N,N,N,N,N,N,N
        db N,N,N,K,N,N,N,N,N,N,N,N,N,N,O,N
        db N,N,N,K,N,N,N,N,N,N,O,N,N,N,N,N
        db N,N,N,K,N,N,O,N,N,N,N,N,N,N,N,N
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db N,N,N,N,N,N,N,N,N,N,N,K,N,N,N,O
        db N,N,N,N,N,N,N,N,N,N,N,K,N,N,N,N
        db N,N,N,N,N,N,N,O,N,N,N,K,N,N,N,N
        db N,N,N,O,N,N,N,N,N,N,N,K,N,N,N,N
        db N,N,N,N,N,N,N,N,N,N,N,K,N,N,N,N
        db N,N,N,N,N,N,N,N,N,N,N,K,O,N,N,N
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

tile_brick:
        db O,O,O,O,O,O,O,K,O,O,O,O,O,O,O,K
        db N,N,N,N,N,N,N,K,N,N,N,N,N,N,N,K
        db N,N,N,N,N,N,N,K,N,N,N,N,N,N,N,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db O,O,O,K,O,O,O,O,O,O,O,K,O,O,O,O
        db N,N,N,K,N,N,N,N,N,N,N,K,N,N,N,N
        db N,N,N,K,N,N,N,N,N,N,N,K,N,N,N,N
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db O,O,O,O,O,O,O,K,O,O,O,O,O,O,O,K
        db N,N,N,N,N,N,N,K,N,N,N,N,N,N,N,K
        db N,N,N,N,N,N,N,K,N,N,N,N,N,N,N,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db O,O,O,K,O,O,O,O,O,O,O,K,O,O,O,O
        db N,N,N,K,N,N,N,N,N,N,N,K,N,N,N,N
        db N,N,N,K,N,N,N,N,N,N,N,K,N,N,N,N
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

tile_qblock:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db K,W,W,W,W,W,W,W,W,W,W,W,W,W,W,K
        db K,W,K,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,K,Y,K
        db K,W,Y,Y,Y,N,N,N,N,N,Y,Y,Y,Y,Y,K
        db K,W,Y,Y,N,N,Y,Y,Y,N,N,Y,Y,Y,Y,K
        db K,W,Y,Y,N,N,Y,Y,Y,N,N,Y,Y,Y,Y,K
        db K,W,Y,Y,Y,Y,Y,Y,Y,N,N,Y,Y,Y,Y,K
        db K,W,Y,Y,Y,Y,Y,Y,N,N,Y,Y,Y,Y,Y,K
        db K,W,Y,Y,Y,Y,Y,N,N,Y,Y,Y,Y,Y,Y,K
        db K,W,Y,Y,Y,Y,Y,N,N,Y,Y,Y,Y,Y,Y,K
        db K,W,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,K
        db K,W,Y,Y,Y,Y,Y,N,N,Y,Y,Y,Y,Y,Y,K
        db K,W,Y,Y,Y,Y,Y,N,N,Y,Y,Y,Y,Y,Y,K
        db K,W,K,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,K,Y,K
        db K,W,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

tile_empty:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db K,O,O,O,O,O,O,O,O,O,O,O,O,O,O,K
        db K,O,K,N,N,N,N,N,N,N,N,N,N,K,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,O,K,N,N,N,N,N,N,N,N,N,N,K,N,K
        db K,O,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

tile_pipe_tl:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,G,G,G,L,L,L,L,L,L,G,G,L,L,G
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

tile_pipe_tr:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,K,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

tile_pipe_bl:
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G
        db A,A,K,G,G,L,L,L,L,L,L,G,G,L,L,G

tile_pipe_br:
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A
        db G,G,G,G,G,G,G,G,G,G,G,G,G,K,A,A

tile_stair:
        db W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,K
        db W,W,W,W,W,W,W,W,W,W,W,W,W,W,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,W,O,O,O,O,O,O,O,O,O,O,O,O,K,K
        db W,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

; transparent tiles (drawn with DrawSprite)
spr_pole:
        db 16, 16                     ; width, height
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,L,L,_,_,_,_,_,_,_
