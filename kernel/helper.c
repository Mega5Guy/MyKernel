#define COM1 0x3F8
#include <stdint.h>

#define u8 uint8_t
#define u16 uint16_t
#define u32 uint32_t
#define u64 uint64_t

#define i8 int8_t
#define i16 int16_t
#define i32 int32_t
#define i64 int64_t


static inline void outb(u16 port, u8 value){
    asm volatile ("outb %0, %1" : : "a"(value), "Nd"(port));
};

static inline u8 inb(u16 port){
    u8 ret;
    asm volatile ("inb %1, %0" : "=a"(ret) : "Nd"(port));
    return ret;
}
void serial_init(void){
    outb(COM1 + 1, 0x00); // Disable interrupts
    outb(COM1 + 3, 0x80); // Enable DLAB
    outb(COM1 + 0, 0x03); // Divisor low byte (38400 baud)
    outb(COM1 + 1, 0x00); // Divisor high byte
    outb(COM1 + 3, 0x03); // 8 bits, no parity, one stop bit
    outb(COM1 + 2, 0xC7); // Enable FIFO
    outb(COM1 + 4, 0x03); // DTR/RTS set, serial IRQ output disabled
}

int serial_ready(void){
    return inb(COM1 + 5) & 0x20;
}

void serial_write(char c){
    while(!serial_ready());
    outb(COM1, c);
}

void serial_print(const char *str){
    while(*str){
        serial_write(*str++);
    }
};

void vga_pixel_arr_write(){
}
