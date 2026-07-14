#!/bin/bash
set -euo pipefail
mkdir -p build
nasm -f bin bootsector.asm -o build/boot.bin -Wall

#IDT
nasm -f elf32 kernel/interrupt-handler.asm -o build/interrupt-handler.o



#Build a ELF format binary that does not link yet
gcc -m32 \
    -ffreestanding \
    -fno-pic \
    -fno-pie \
    -fno-stack-protector \
    -std=gnu11 \
    -c kernel/Kernel.c \
    -o build/K.o

#Link with my linker script
ld -m elf_i386 \
    -T linker.ld \
    build/K.o \
    build/interrupt-handler.o \
    -o build/K.elf

#convert into raw binary
objcopy -O binary build/K.elf build/kernel.bin

cat build/boot.bin build/kernel.bin > OS.img
truncate -s 1024 OS.img
echo "qemu"
qemu-system-x86_64 -drive file=OS.img,format=raw #I guess I need no space between the comma and format for some reason
