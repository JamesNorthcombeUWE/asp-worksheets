%include "asm_io.inc"

segment .data
        prompt    db  "Enter a number: ", 0
        msg_if1   db  "if (n == 0) ebx = 1 else ebx = 2     ->  ebx = ", 0
        msg_if2   db  "if (n >= 5) ebx = 1 else ebx = 2     ->  ebx = ", 0
        msg_for   db  "for (i = 10; i > 0; i--) sum += i    ->  sum = ", 0
        msg_abs   db  "if (n < 0) n = -n                    ->  n = ", 0
        msg_while db  "while (i > 0) { count++; i--; }      ->  count = ", 0
        msg_do    db  "do { count++; i--; } while (i > 0)   ->  count = ", 0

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

        ; ==== Book section 2.2 ====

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
        mov     ebx, eax
        mov     eax, msg_for
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        ; ==== Book section 2.3 ====

        ; ---- Example 4 (if with no else): if (n < 0) n = -n; ----
        mov     eax, [num]
        cmp     eax, 0
        jge     endif4                  ; condition (n < 0) false -> skip then block
        neg     eax                     ; then block: n = -n
endif4:
        mov     ebx, eax
        mov     eax, msg_abs
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        ; ---- Example 5 (while, tested at the TOP) ----
        ; count = 0; i = n; while (i > 0) { count++; i--; }
        mov     ebx, 0                  ; count = 0
        mov     ecx, [num]              ; i = n
while5:
        cmp     ecx, 0
        jle     endwhile5               ; condition (i > 0) false -> leave loop
        inc     ebx                     ; count++
        dec     ecx                     ; i--
        jmp     while5                  ; back to the test
endwhile5:
        mov     eax, msg_while
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        ; ---- Example 6 (do-while, tested at the BOTTOM) ----
        ; count = 0; i = n; do { count++; i--; } while (i > 0);
        mov     ebx, 0                  ; count = 0
        mov     ecx, [num]              ; i = n
do6:
        inc     ebx                     ; count++   (body runs first...)
        dec     ecx                     ; i--
        cmp     ecx, 0                  ; ...then the test
        jg      do6                     ; condition (i > 0) true -> go round again
        mov     eax, msg_do
        call    print_string
        mov     eax, ebx
        call    print_int
        call    print_nl

        popa
        mov     eax, 0
        ret