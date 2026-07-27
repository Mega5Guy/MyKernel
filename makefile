ASM := nasm
CC  ?= cc
LD  := ld

BUILD_DIR   := build
KERNEL_DIR  := kernel
BOOT_DIR    := boot
IMAGE       := OS.img
SECTOR_SIZE := 512

CFLAGS := -m32 \
          -ffreestanding \
          -fno-pic \
          -fno-pie \
          -fno-stack-protector \
          -std=gnu11 \
          -Wall \
          -Wextra \
          -MMD \
          -MP

CPPFLAGS := -I$(KERNEL_DIR)
LDFLAGS  := -m elf_i386 -T linker.ld

C_SRCS := $(wildcard $(KERNEL_DIR)/*.c $(KERNEL_DIR)/drivers/*.c)
C_OBJS := $(patsubst $(KERNEL_DIR)/%.c,$(BUILD_DIR)/%.o,$(C_SRCS))

ENTRY_OBJ := $(BUILD_DIR)/entry.o
ISR_OBJS  := $(BUILD_DIR)/interrupt-handler.o

KERNEL_OBJS := $(ENTRY_OBJ) \
               $(C_OBJS) \
               $(ISR_OBJS)

KERNEL_ELF := $(BUILD_DIR)/kernel.elf
KERNEL_BIN := $(BUILD_DIR)/kernel.bin
BOOT_BIN   := $(BUILD_DIR)/boot.bin
DEPS       := $(C_OBJS:.o=.d)

.PHONY: all help run clean
.DELETE_ON_ERROR:

all: $(IMAGE)

help:
	@printf 'Targets:\n'
	@printf '  make            Build $(IMAGE)\n'
	@printf '  make run        Boot $(IMAGE) in QEMU\n'
	@printf '  make clean      Remove build outputs\n'

$(BUILD_DIR):
	mkdir -p $@

$(BUILD_DIR)/%.o: $(KERNEL_DIR)/%.c | $(BUILD_DIR)
	mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/%.o: $(KERNEL_DIR)/%.asm | $(BUILD_DIR)
	mkdir -p $(@D)
	$(ASM) -f elf32 $< -o $@

$(KERNEL_ELF): $(KERNEL_OBJS) linker.ld | $(BUILD_DIR)
	$(LD) $(LDFLAGS) $(KERNEL_OBJS) -o $@

$(KERNEL_BIN): $(KERNEL_ELF)
	objcopy -O binary $< $@

$(BOOT_BIN): $(BOOT_DIR)/bootsector.asm $(BOOT_DIR)/protected-mode.asm $(KERNEL_BIN) | $(BUILD_DIR)
	kernel_size=$$(stat -c%s $(KERNEL_BIN)); \
	kernel_sectors=$$((($$kernel_size + $(SECTOR_SIZE) - 1) / $(SECTOR_SIZE))); \
	$(ASM) -f bin $< -o $@ -Wall -DKERNEL_SECTORS=$$kernel_sectors

$(IMAGE): $(BOOT_BIN) $(KERNEL_BIN)
	kernel_size=$$(stat -c%s $(KERNEL_BIN)); \
	kernel_sectors=$$((($$kernel_size + $(SECTOR_SIZE) - 1) / $(SECTOR_SIZE))); \
	cat $(BOOT_BIN) $(KERNEL_BIN) > $@; \
	truncate -s $$(((1 + $$kernel_sectors) * $(SECTOR_SIZE))) $@

run: $(IMAGE)
	qemu-system-x86_64 -drive file=$<,format=raw -serial stdio

clean:
	rm -rf $(BUILD_DIR) $(IMAGE)

-include $(DEPS)
