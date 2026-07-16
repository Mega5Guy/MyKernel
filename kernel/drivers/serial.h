#ifndef HELPER_H
#define HELPER_H

#define COM1 0x3F8
#include "../types.h"


//Serial
static inline void outb(u16 port, u8 value);
static inline u8 inb(u16 port);
void serial_init(void);
int serial_ready(void);
void serial_write(char c);
void serial_print(const char *str);

#endif