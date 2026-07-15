ASM     = nasm
LD      = ld

CFLAGS  = -m32 \
          -ffreestanding \
          -fno-pic \
          -fno-pie \
          -fno-stack-protector \
          -std=gnu11

LDFLAGS = -m elf_i386 -T linker.ld

.PHONY: all run clean

all: OS.img

build:
	mkdir -p build

build/boot.bin: bootsector.asm | build
	$(ASM) -f bin $< -o $@ -Wall

build/entry.o: kernel/entry.asm | build
	$(ASM) -f elf32 $< -o $@

build/interrupt-handler.o: kernel/interrupt-handler.asm | build
	$(ASM) -f elf32 $< -o $@

build/K.o: kernel/Kernel.c | build
	$(CC) $(CFLAGS) -c $< -o $@

build/K.elf: \
	build/entry.o \
	build/K.o \
	build/interrupt-handler.o \
	linker.ld
	$(LD) $(LDFLAGS) build/entry.o build/K.o build/interrupt-handler.o -o $@

build/kernel.bin: build/K.elf
	objcopy -O binary $< $@

OS.img: build/boot.bin build/kernel.bin
	cat $^ > $@
	truncate -s 1024 $@

run: OS.img
	qemu-system-x86_64 -drive file=$<,format=raw

clean:
	rm -rf build OS.img