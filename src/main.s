format ELF64 executable 3
entry start


segment readable executable

include "sys.s"
start:


    push mark          ; 8th argument on stack
    push uwu           ; 7th argument on stack
    mov r9, doe        ; 6th argument in r9
    mov r8, john       ; 5th argument in r8
    mov rcx, 69        ; 4th argument in rcx
    mov rdx, 420       ; 3rd argument in rdx
    mov rsi, mark      ; 2nd argument in rsi
    mov rdi, msg       ; 1st argument in rdi
    call printf

    mov r8, smiley       ; 5th argument in r8
    mov rcx, 1234567890  ; 4th argument in rcx
    mov rdx, 69          ; 3rd argument in rdx
    mov rsi, 420         ; 2nd argument in rsi
    mov rdi, long_msg    ; 1st argument in rdi
    call printf          ; call printf

    sys_exit 0

segment readable

msg cstr "Oh hi %s %d (%d) [%s %s %s %s]", 0xA
mark cstr "Mark"
john cstr "John"
doe cstr "Doe"
uwu cstr "uwu"
smiley cstr ":)"

long_msg cstr "I am a very very long message to demonstrate the printf implementation working correctly without any issues. This message contains multiple sentences, various punctuation marks, and aims to test the robustness of the printf function. Let's include some numbers as well: %d, %d, and %d. Finally, we will end this long message with a smiley face! %s", 0xA
