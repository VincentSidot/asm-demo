format ELF64 executable 3
entry start

define MAX_PRINTF_BUFFER_SIZE 16 * 32 ; 512 bytes

; - Stack grows downwards
; - Stack must be 16-byte aligned at function call
; - Non volatile registers are: rbx, rbp, r12, r13, r14, r15
; - Calling convention:
;     - First 6 integer/pointer arguments are passed in rdi, rsi, rdx, rcx, r8, r9
;     - 7+ arguments are passed on the stack

define SYS_write 1
; ...
define SYS_exit 60

define STDIN 0
define STDOUT 1
define STDERR 2

define COLOR_RED 0x1b,0x5b,0x30,0x3b,0x33,0x31,0x6d
define COLOR_YELLOW 0x1b,0x5b,0x33,0x33,0x6d
define COLOR_GREEN 0x1b,0x5b,0x33,0x32,0x6d
define COLOR_RESET 0x1b,0x5b,0x30,0x6d
define RESET_PREV_LINE 0x1b,0x5b,0x31,0x41,0xd,0x1b,0x5b,0x4b

struc array [data] {
    common
    . db data
    .size = $ - .
}

struc cstr [data] {
    common
    . db data, 0x0
    .size = $ - .
}

macro brk {
 int 3; hardware breakpoint
}

macro TODO [msg] {
    common
    local .data
    mov rdi, .data
    call puts
    sys_exit 1
    .data: db COLOR_YELLOW, "TODO: " ,COLOR_RESET, msg, 0xA, 0x0
}

macro error [msg] {
    common
    local .data
    mov rdi, .data
    call puts
    sys_exit 1
    .data: db COLOR_RED, "ERROR: " ,COLOR_RESET, msg, 0xA, 0x0
}


macro sys_exit code {
    mov rax, SYS_exit
    mov rdi, code
    syscall
}


segment readable executable

; @description: fetch length of a null-terminated string
; @arg {string} [rdi] address of the string
; @returns {length} [rax] length of the string
; @clobbers rax, rdi
strlen:
    xor rax, rax
    .loop:
        cmp byte [rdi + rax], 0
        je .done
        inc rax
        jmp .loop
    .done:
    ret

; @description Perform a syscall to write a string to stdout
; @arg {string} [rdi] address of the string to write
; @returns nothing
; @clobbers rax, rdi, rsi, rdx
puts:
    ; calculate string length
    call strlen
    mov rdx, rax

    mov rsi, rdi
    mov rdi, STDOUT

    mov rax, SYS_write
    syscall
    ret

; @description printf implementation
; @arg {string} [rdi] format string
; @arg {...} additional arguments on the stack
; @returns nothing
; @clobbers []
printf:
    push r12 ; buffer offset
    push r13 ; arg index
    push r14 ; decimal printing
    push r15 ; fmt string pointer
    push rbp; set up stack frame
    mov rbp, rsp

    ; reserve space for buffer
    sub rsp, MAX_PRINTF_BUFFER_SIZE; allocate buffer on stack

    ; check overflow after pushing to buffer
    macro push_buffer value, label {
        mov byte [r12], value
        inc r12
        cmp r12, rbp; check if buffer full
        jnz label
        mov r14, rsp ; save rsp
        push label; push the label
        jmp .print_buffer
    }

    ; walk fmt string to identify format specifiers
    ; for each specifier, retrieve corresponding argument from stack
    ; and format it into the buffer
    mov r12, rsp ; buffer offset
    xor r13, r13 ; arg index
    mov r15, rdi; use r15 to hold original format string pointer
    .begin_fmt:
        mov al, [r15]
        cmp al, 0
        je .done_fmt
        cmp al, '%'
        je .handle_fmt
        ; regular character, copy to buffer
        .write_char:
        inc r15
        push_buffer al, .begin_fmt
    .handle_fmt:
        inc r15
        mov al, [r15]
        inc r15 ; consume format specifier
        cmp al, 'c'
        je .fmt_char
        cmp al, 's'
        je .fmt_string
        cmp al, 'd'
        je .fmt_decimal
        cmp al, '%'
        jne .fmt_invalid ; unsupported specifier, skip
        ; literal '%'
        dec r15; unconsume format specifier
        jmp .write_char
    .fmt_invalid:
        ; TODO: better error message
        error "Unsupported format specifier in printf"
    .fmt_char:
        call .fetch_arg; arg in rax
        push_buffer al, .begin_fmt
    .fmt_string:
        call .fetch_arg; ptr in rax
        ; rax => sub-string pointer
        ; rsp => buffer base
        ; r12 => buffer offset
        .fmt_string_loop:
            mov sil, [rax]; rsi can be clobbered as we have at least consumed one arg
            cmp sil, 0
            je .begin_fmt
            inc rax
            push_buffer sil, .fmt_string_loop
        jmp .begin_fmt
    .fmt_decimal:
        call .fetch_arg; value in rax
        test rax, rax; check if zero
        jnz .fmt_decimal_nonzero
        push_buffer '0', .begin_fmt
        .fmt_decimal_nonzero:
            mov r14, rdx; save rdx
            mov rdi, 10
            xor rsi, rsi; rsi safe to clobber (arg already consumed)
            .fmt_decimal_loop:
                xor rdx, rdx
                div rdi; rax = rax / 10, rdx = rax % 10
                add rdx, '0'; convert to ASCII
                ; store digit in reverse order
                dec rsp
                mov byte [rsp], dl; store digit (in reverse order)
                inc rsi; count digits
                test rax, rax
                jnz .fmt_decimal_loop

        mov rdx, r14 ; restore rdx
        .fmt_decimal_write_loop:
            mov al, [rsp]
            mov byte [r12], al
            inc r12
            inc rsp
            dec rsi
            jz .fmt_decimal_done_loop
            cmp r12, rbp; check if buffer full
            jnz .fmt_decimal_write_loop
            mov r14, rsp ; save rsp
            add r14, rsi ; adjust saved rsp to point to remaining digits
            push .fmt_decimal_write_loop
            jmp .print_buffer
        .fmt_decimal_done_loop:
        jmp .begin_fmt
    .print_buffer:
    push rdi
    push rsi
    push rdx

    sub r12, r14 ; calculate length
    mov rdi, STDOUT
    mov rsi, r14 ; buffer
    mov rdx, r12 ; length
    mov rax, SYS_write
    syscall
    mov r12, r14 ; reset buffer pointer

    pop rdx
    pop rsi
    pop rdi
    ret

    .done_fmt:
        mov r14, rsp ; save buffer pointer
        ; write buffer to stdout
        call .print_buffer
        ; restore regs
        add rsp, MAX_PRINTF_BUFFER_SIZE; free buffer
        pop rbp
        pop r15
        pop r14
        pop r13
        pop r12
        ret
    ; begin arguments selector
    ; @description fetch the nth arguments from calling convention
    ; @arg {nth} [r13] index of the argument to fetch (0-based)
    ; @arg... arguemnts mathching the calling convention
    ; @returns {value} [rax] value of the nth argument
    .fetch_arg: ; fetch arg to rax then jmp back to
    cmp r13, 4
    jg .jstack
    inc r13
    jmp QWORD [.jtable + r13 * 8]
    .jtable:
        dq 0    ; unsused padding
        dq .jrsi; arg 0
        dq .jrdx; arg 1
        dq .jrcx; arg 2
        dq .jr8 ; arg 3
        dq .jr9 ; arg 4
    .jrsi:
    mov rax, rsi
    ret
    .jrdx:
    mov rax, rdx
    ret
    .jrcx:
    mov rax, rcx
    ret
    .jr8:
    mov rax, r8
    ret
    .jr9:
    mov rax, r9
    ret
    .jstack:
    ; rbp + 6 * 8 => program stack (prolog pushs + return address)
    ; 5 arg ==> rbp + 6*8 + (r13 - 5)*8 = rbp + 8*(r13 + 1)
    mov rax, [rbp + 8 * (r13 + 1)]
    inc r13
    ret
; end of arguments selector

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
