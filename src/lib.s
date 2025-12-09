format ELF64

public strlen as '_strlen'
public printf as '_printf'
public puts as '_puts'
public exit as '_exit'

section ".text" executable

include "sys.s"

exit:
    mov rax, SYS_exit
    syscall
