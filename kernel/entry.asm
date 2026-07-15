; Kernel trampoline
[BITS 32]

section .text.start

global _start
extern kinit

_start:
    call kinit

.hang:
    cli
    hlt
    jmp .hang
