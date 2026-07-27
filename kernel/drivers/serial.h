#ifndef SERIAL_H
#define SERIAL_H

#define COM1 0x3F8

//Serial
void serial_init(void);
int serial_ready(void);
void serial_write(char c);
void serial_print(const char *str);

#endif
