# StegoAsm (ImageHider)

Small NASM x86-64 examples demonstrating very simple BMP steganography (hide/extract text in the LSBs of image bytes).

Files in this folder
- `Biblioteca.asm` — helper routines (file I/O, print, terminate) used by the programs.
- `Aplicar.asm` — embeds a text message into a BMP image; supports two modes: single-pass (`s`) and repeated (`r`).
- `Detetar.asm` — extracts a hidden text message from a BMP image.
- `build.sh`, `run_tests.sh`, `clean.sh` — convenience scripts for build, test and cleanup.
- `fcul.bmp` — sample image kept for tests.
- `message.txt` — example input message used by `run_tests.sh`.

Dependencies
- `nasm` (Netwide Assembler)
- `ld` (GNU linker, part of binutils)
- A Linux-like shell environment (Linux or WSL). The scripts and build commands were tested on Linux/WSL.

Build
Assemble and link the programs (run from the `StegoAsm` directory):

```sh
nasm -f elf64 Biblioteca.asm -o Biblioteca.o
nasm -f elf64 Aplicar.asm -o Aplicar.o
ld -o aplicar Aplicar.o Biblioteca.o

nasm -f elf64 Detetar.asm -o Detetar.o
ld -o detetar Detetar.o Biblioteca.o
```

Usage examples

- Embed (single-pass):

```sh
./aplicar s message.txt fcul.bmp fcul_mod_S.bmp
```

- Embed (repeat):

```sh
./aplicar r message.txt fcul.bmp fcul_mod_R.bmp
```

- Extract (note the program expects a dummy first argument; pass any char as the first arg):

```sh
./detetar x fcul_mod_S.bmp > extracted.txt
# or print to stdout: ./detetar x fcul_mod_S.bmp
```

Explanation: `Aplicar` takes four arguments: mode (`s` or `r`), path to the text file to embed, input BMP and output BMP. `Detetar` currently expects a dummy first argument (historical argv handling) followed by the BMP filename — e.g. `./detetar x file.bmp`.

Quick test (one-liner)

```sh
./build.sh && ./aplicar s message.txt fcul.bmp fcul_mod_S.bmp && ./detetar x fcul_mod_S.bmp > extracted.txt
```

Scripts
- `build.sh`: assembles and links both programs.
- `run_tests.sh`: runs `build.sh`, embeds `message.txt` into the sample image and extracts to `extracted.txt`.
- `clean.sh`: removes `*.o`, produced binaries, `extracted.txt` and generated `fcul_mod_*.bmp` images.




