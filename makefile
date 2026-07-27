ASM     = nasm
LD      = ld
SECTOR_SIZE = 512

CFLAGS  = -m32 \
          -ffreestanding \
          -fno-pic \
          -fno-pie \
          -fno-stack-protector \
          -std=gnu11

LDFLAGS = -m elf_i386 -T linker.ld

CINCLUDES = -Ikernel

.PHONY: all run clean

all: OS.img

build:
	mkdir -p build

#Assembly
build/boot.bin: boot/bootsector.asm boot/protected-mode.asm build/kernel.bin | build
	kernel_size=$$(stat -c%s build/kernel.bin); \
	kernel_sectors=$$((($$kernel_size + $(SECTOR_SIZE) - 1) / $(SECTOR_SIZE))); \
	$(ASM) -f bin $< -o $@ -Wall -DKERNEL_SECTORS=$$kernel_sectors

build/entry.o: kernel/entry.asm | build
	$(ASM) -f elf32 $< -o $@

build/interrupt-handler.o: kernel/interrupt-handler.asm | build
	$(ASM) -f elf32 $< -o $@

build/io.o: kernel/io.c | build
	$(CC) $(CFLAGS) $(CINCLUDES) -c $< -o $@

#Drivers
build/serial.o: kernel/drivers/serial.c build/io.o | build
	$(CC) $(CFLAGS) $(CINCLUDES) -c $< -o $@



#Actual kernel
build/K.o: kernel/Kernel.c | build
	$(CC) $(CFLAGS) $(CINCLUDES) -c $< -o $@

build/K.elf: \
	build/entry.o \
	build/K.o \
	build/io.o \
	build/interrupt-handler.o \
	build/serial.o \
	linker.ld
	$(LD) $(LDFLAGS) build/entry.o \
	build/K.o \
	build/io.o \
	build/interrupt-handler.o \
	build/serial.o \
	-o $@

build/kernel.bin: build/K.elf
	objcopy -O binary $< $@

OS.img: build/boot.bin build/kernel.bin
	kernel_size=$$(stat -c%s build/kernel.bin); \
	kernel_sectors=$$((($$kernel_size + $(SECTOR_SIZE) - 1) / $(SECTOR_SIZE))); \
	cat $^ > $@; \
	truncate -s $$(((1 + $$kernel_sectors) * $(SECTOR_SIZE))) $@

run: OS.img
	qemu-system-x86_64 -drive file=$<,format=raw -serial stdio

clean:
	rm -rf build OS.img
