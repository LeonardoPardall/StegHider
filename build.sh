#!/usr/bin/env bash
# Build script for ImageHider (Linux / WSL)
set -euo pipefail
ROOT=$(dirname "$0")
cd "$ROOT"

echo "Assembling Biblioteca.asm..."
nasm -f elf64 Biblioteca.asm -o Biblioteca.o

echo "Assembling Aplicar.asm..."
nasm -f elf64 Aplicar.asm -o Aplicar.o

echo "Linking aplicar..."
ld -o aplicar Aplicar.o Biblioteca.o

echo "Assembling Detetar.asm..."
nasm -f elf64 Detetar.asm -o Detetar.o

echo "Linking detetar..."
ld -o detetar Detetar.o Biblioteca.o

echo "Build complete. Binaries: ./aplicar ./detetar"
