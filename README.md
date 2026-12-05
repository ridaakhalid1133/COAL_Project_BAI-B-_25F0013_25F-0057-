# COAL_Super-Mario-Project_sem3
16-bit Assembly Super Mario Game — COAL Semester Project
# Super Mario Engine - COAL Semester Project

16-bit platform game in x86 assembly (NASM, DOSBox, VGA mode 13h).

## Team
| Name | Roll number | Modules |
|---|---|---|
| Rida Khalid | 25F-0013 | 1, 2, 3, 5, 6, 9, 10, 15 |
| Fatima Saqib | 25F-0057 | 4, 7, 8, 11, 12, 13, 14 |

## Build
Windows (cmd, NASM in PATH) or inside DOSBox with NASM: `build.bat`

Mac: `brew install nasm` (once), then `./build.sh`

Manual command: `nasm -f bin -I src/ src/mario.asm -o MARIO.COM`

## Run (DOSBox)
    mount c <path to this folder>
    c:
    config -set cpu cycles=max
    mario

## Controls
| Key | Action |
|---|---|
| Left / Right | Walk |
| Left Shift | Run |
| Space | Jump (hold = higher) |
| Up / Down, Enter | Menu |
| P | Pause / resume |
| Esc | Back to title / exit from title |

## Debug keys
| Key | Where | Effect |
|---|---|---|
| 1 | playing | time = 5 seconds |
| 2 | playing | coins = 99 |
| T | title | colour test screen on / off |

## Files
| File | Module | Content |
|---|---|---|
| mario.asm, const.asm, data.asm | 1 | entry, main loop, exit, constants, variables |
| video.asm | 2 | video mode, PutPixel, FillRect, colour test |
| map.asm, level.asm, tiles.asm | 3 | level data, GetTile, tile drawing |
| sprites.asm, art.asm | 4 | sprite drawing and artwork |
| buffer.asm | 5 | off-screen frame buffer |
| camera.asm | 6 | scrolling |
| keyboard.asm | 7 | INT 09h handler |
| timer.asm | 8 | INT 08h handler, game clock |
| player.asm | 9 | movement and physics |
| collide.asm | 10 | tile and rectangle collision |
| enemy.asm | 11 | Goomba, Koopa, shells |
| items.asm | 12 | blocks, coins, mushroom |
| hud.asm, font.asm | 13 | score, lives, text, HUD |
| states.asm | 14 | state machine and screens |
| winlose.asm | 15 | death, win, restart |

## Memory choices
The program is a .COM file, so code, data and stack share one 64 KB segment.
The frame buffer (64000 bytes) uses the free segment directly above it
(CS + 1000h). At start the program checks PSP word 02h to make sure that
memory exists. The level is stored twice: `orig_map` is never changed,
`work_map` is the copy being played, restored with `REP MOVSB`.

## Game states
Title shows the menu. Playing runs the game; P goes to Paused, Esc to the
title. Death goes to Dying, then Life-lost (back to Playing) or Game-over.
Touching the flag goes to the Win sequence, then Level-complete. Enter on
Game-over or Level-complete returns to the title. Exit restores the vectors,
the timer rate and text mode.

## Deviations from the manual
* Positions are stored as a 16-bit pixel word plus an 8-bit fraction, because
  a single 8.8 word cannot hold x values above 255 in a 960 pixel level.
  Velocities are normal 8.8 words.
* The timer chip is reprogrammed to 30 Hz. The old BIOS handler is still
  called at its normal 18.2 Hz rate.
* `cpu 186` is used for PUSHA/POPA, PUSH immediate and SHL reg, n.
* Walking enemies also turn around when they meet a standing shell.
* Bumping a brick as Small Mario has no animation (optional in the manual).
* Game state shared by many procedures (Mario, camera, score) is kept in
  variables; values that differ per call are passed on the stack.

## AI assistance
Code was developed with the help of an AI tool, as permitted by the instructor.

## Bonus
Walking animation (stand and run frames alternate).

## Known limitations
* One level, no sound.
* Needs about 5000 DOSBox cycles or more for full speed (use cycles=max).
* Growing to Super Mario does not check for a low ceiling (the level has none
  low enough).
