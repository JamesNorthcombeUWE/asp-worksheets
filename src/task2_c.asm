%include "asm_io.inc"

segment .data
        prompt  db  "Enter a number: ", 0
        msg_if1 db  "if (n == 0) ebx = 1 else ebx = 2  ->  ebx = ", 0
        msg_if2 db  "if (n >= 5) ebx = 1 else ebx = 2  ->  ebx = ", 0
        msg_for db  "for (i = 10; i > 0; i--) sum += i  ->  sum = ", 0

segment .bss
        num     resd    1

segment .text
        global  asm_main
asm_main:
        pusha

        mov     eax, prompt
        call    print_string
        call    read_int
        mov     [num], eax

        ; ---- Example 1: if (n == 0) ebx = 1; else ebx = 2; ----
        mov     eax, [num]
        cmp     eax, 0                  ; sets ZF if eax - 0 == 0
        jz      thenblock1              ; ZF set -> n was 0
        mov     ebx, 2                  ; else part
        jmp     next1                   ; skip the then part
thenblock1:
        mov     ebx, 1                  ; then part
next1:
        mov     eax, msg_if1
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        ; ---- Example 2: if (n >= 5) ebx = 1; else ebx = 2; ----
        mov     eax, [num]
        cmp     eax, 5
        jge     thenblock2              ; signed "jump if greater or equal"
        mov     ebx, 2                  ; else part
        jmp     next2
thenblock2:
        mov     ebx, 1                  ; then part
next2:
        mov     eax, msg_if2
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        ; ---- Example 3: sum = 0; for (i = 10; i > 0; i--) sum += i; ----
        mov     eax, 0                  ; eax is sum
        mov     ecx, 10                 ; ecx is i
loop_start:
        add     eax, ecx                ; sum += i
        loop    loop_start              ; ecx--, jump back if ecx != 0
        mov     ebx, eax                ; keep the sum safe
        mov     eax, msg_for
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        popa
        mov     eax, 0
        ret