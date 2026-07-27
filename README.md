# MyKernel
This is my little kernel test, expect there to be bad code everywhere, this isn't mean't to be used

Languages used:
* x86
* C
* Zig
* Rust

Please note that there won't be many drivers, just legacy ones that are simple enough, writing an ATA driver would be pretty fun, making my 57th ethernet driver is miserable. So expect there just to be legacy generic drivers

#### Build
`make OS.img`
#### Run with qemu
`make run`
#### Build and test without leaving any extra files after its done
`make .PHONY`