; =====================================================================
; const.asm  -  Module 1: all named constants (no code, no memory used)
; =====================================================================

; ---- screen and level ----
SCREEN_W        equ 320
SCREEN_H        equ 200
VIDEO_SEG       equ 0A000h
TILE_SIZE       equ 16
LEVEL_COLS      equ 60
LEVEL_ROWS      equ 12
LEVEL_W         equ 960         ; 60 * 16 pixels
MAP_H           equ 192         ; 12 * 16 pixels
MAP_BYTES       equ 720         ; 60 * 12
CAMERA_MAX      equ 640         ; LEVEL_W - SCREEN_W
CAMERA_FOLLOW   equ 160

; ---- colours (default VGA palette) ----
_               equ 0           ; transparent (never drawn)
K               equ 16          ; black (colour 0 is reserved for transparent)
B               equ 1           ; blue
G               equ 2           ; green
R               equ 4           ; red
N               equ 6           ; brown
A               equ 78          ; sky blue
L               equ 10          ; light green
D               equ 8           ; dark gray
S               equ 66          ; skin
Y               equ 44          ; yellow
O               equ 42          ; orange
W               equ 15          ; white

COL_SKY         equ A
COL_BLACK       equ K
COL_WHITE       equ W
COL_YELLOW      equ Y
COL_RED         equ R

; ---- tile codes ----
T_SKY           equ 0
T_GROUND        equ 1
T_BRICK         equ 2
T_QCOIN         equ 3
T_QMUSH         equ 4
T_EMPTY         equ 5
T_STAIR         equ 10          ; codes 1..10 are solid
T_COIN          equ 11
T_POLE          equ 12

; ---- scan codes ----
KEY_ESC         equ 01h
KEY_1           equ 02h         ; debug: time = 5
KEY_2           equ 03h         ; debug: coins = 99
KEY_T           equ 14h         ; title screen: colour test
KEY_P           equ 19h
KEY_ENTER       equ 1Ch
KEY_LSHIFT      equ 2Ah
KEY_SPACE       equ 39h
KEY_UP          equ 48h
KEY_LEFT        equ 4Bh
KEY_RIGHT       equ 4Dh
KEY_DOWN        equ 50h

; ---- timer ----
PIT_DIVISOR     equ 39773       ; 1193182 / 39773 = 30 ticks per second
TICKS_PER_SEC   equ 30

; ---- physics, 8.8 fixed point (256 = 1 pixel per frame) ----
WALK_ACC        equ 0020h
BRAKE_ACC       equ 0040h
FRICTION        equ 0010h
MAX_WALK        equ 0180h
MAX_RUN         equ 0280h
GRAVITY         equ 0040h
JUMP_SPEED      equ -0580h
JUMP_CUT        equ -0200h
MAX_FALL        equ 0400h
STOMP_BOUNCE    equ -0300h
DEATH_HOP       equ -0500h
GOOMBA_SPEED    equ 0080h
KOOPA_SPEED     equ 00C0h
SHELL_SPEED     equ 0300h
MUSH_SPEED      equ 0100h

; ---- game limits ----
START_LIVES     equ 3
MAX_LIVES       equ 99
LEVEL_TIME      equ 300
MARIO_START_X   equ 32
MARIO_START_Y   equ 144
MARIO_MAX_X     equ LEVEL_W - 16
INVULN_TICKS    equ 60          ; 2 seconds
FLAT_TICKS      equ 30          ; 1 second
KICK_GRACE      equ 8           ; frames
DEATH_TICKS     equ 45          ; 1.5 seconds
LIFELOST_TICKS  equ 60          ; 2 seconds
SLIDE_TICKS     equ 40
WALK_TICKS      equ 30
POLE_X          equ 54 * 16
DOOR_X          equ 920         ; castle door (world x)
MAX_SCORE_LO    equ 423Fh       ; 999999 = 000F423Fh
MAX_SCORE_HI    equ 000Fh

; ---- entity record (enemies and mushrooms share it) ----
E_TYPE          equ 0           ; byte
E_STATE         equ 1           ; byte
E_X             equ 2           ; word, world pixel x
E_Y             equ 4           ; word, pixel y (top)
E_XF            equ 6           ; byte, x fraction
E_YF            equ 7           ; byte, y fraction
E_VX            equ 8           ; word, 8.8
E_VY            equ 10          ; word, 8.8
E_TIMER         equ 12          ; byte, flat time / kick grace
E_GROUND        equ 13          ; byte, 1 = standing
E_SIZE          equ 14

TYPE_GOOMBA     equ 1
TYPE_KOOPA      equ 2
TYPE_MUSH       equ 3

ST_WAIT         equ 0           ; not started yet
ST_WALK         equ 1
ST_FLAT         equ 2           ; stomped goomba
ST_SHELL        equ 3           ; shell standing still
ST_SLIDE        equ 4           ; shell sliding
ST_DEAD         equ 5           ; removed

ENEMY_COUNT     equ 7
MUSH_COUNT      equ 2
ENTITY_COUNT    equ ENEMY_COUNT + MUSH_COUNT
MAX_ACTIVE      equ 8

; ---- game states ----
GS_TITLE        equ 0
GS_PLAYING      equ 1
GS_PAUSED       equ 2
GS_DYING        equ 3
GS_LIFELOST     equ 4
GS_WINSEQ       equ 5
GS_COMPLETE     equ 6
GS_GAMEOVER     equ 7
GS_EXIT         equ 8

FLIP_X          equ 1           ; DrawSprite flag: mirror left/right
