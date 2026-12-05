#!/bin/sh
cd "$(dirname "$0")" && nasm -f bin -I src/ src/mario.asm -o MARIO.COM && echo "Built MARIO.COM"
