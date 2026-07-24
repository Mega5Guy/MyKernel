//Kernel.c
#include "drivers/serial.h"
#include "types.h"

extern char __bss_start[];
extern char __bss_end[];

struct IDTEntry {
    u16 offset_low;
    u16 selector;
    u8 zero;
    u8 type_attr;
    u16 offset_high;
} __attribute__((packed));
struct IDTR {
    u16 limit;
    u32 base;
} __attribute__((packed));


struct IDTEntry idt[256];
struct IDTR idtr;

void IDT_setup();
void idt_set_gate(int num, u32 handler, u16 selector, u8 flags);
void clearBss();

void kinit(){
    clearBss();
    serial_init();
    serial_print("Kernel Init\n");

    serial_print("IDT setup\n");
    IDT_setup();
    serial_print("Hello From the Kernel!\n");
    
    for (;;);
    serial_print("Kernel end\nIf you see this, then the for loop is not doing it's job\nYour cpu may start running random instructions");
};


void idt_set_gate(int num, u32 handler,
    u16 selector, u8 flags) {
    idt[num].offset_low = handler & 0xFFFF;
    idt[num].selector = selector;
    idt[num].zero = 0;
    idt[num].type_attr = flags;
    idt[num].offset_high = (handler >> 16) & 0xFFFF;
}

void IDT_setup(){
    extern void isr0();
    extern void idt_load(struct IDTR*);



    idtr.base = (u32)&idt;
    idtr.limit = sizeof(idt) - 1;

    idt_set_gate(0, (u32)isr0, 0x08 /*Code segment from the GDT*/ , 0x8E /*Present, Ring 0, 32bit interrupt gate*/);

    idt_load(&idtr);

    /*
    //Test IDT to check for divide by zero
    asm volatile (
    "xor %%edx, %%edx\n"
    "mov $1, %%eax\n"
    "div %%edx"
    :
    :
    : "eax", "edx"
    );
    */
}

void clearBss(){
    for (char *p = __bss_start; p < __bss_end; p++)
        *p = 0;
};

