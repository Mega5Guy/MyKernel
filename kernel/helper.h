#ifndef HELPER_H
#define HELPER_H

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


//Serial
static inline void outb(u16 port, u8 value);
static inline u8 inb(u16 port);
void serial_init(void);
int serial_ready(void);
void serial_write(char c);
void serial_print(const char *str);

#endif