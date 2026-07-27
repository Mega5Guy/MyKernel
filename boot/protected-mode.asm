bits 16
enter_protected_mode:
cli
lgdt [gdt_descriptor]

mov eax, cr0
or eax, 1 ;Set Protection Enable(PE) bit
mov cr0, eax

;CPU may continue interpreting instructions as real-mode code without this
jmp dword 0x08:protected_mode

gdt_start:
    dq 0x0000000000000000 ;Null descriptor

    dq 0x00CF9A000000FFFF ;Code

    dq 0x00CF92000000FFFF ; Data

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start