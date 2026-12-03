%include "asm_io.inc"

segment .data
        msg     db      "Sum of 1 to 100 is: ", 0

segment .bss
        array   resd    100             ; 100 x 4-byte integers

segment .text
        global  asm_main
asm_main:
        pusha

        ; ---- loop 1: fill array[i] = i + 1 ----
        mov     ecx, 0                  ; i = 0
fill_loop:
        mov     eax, ecx                ; eax = i
        inc     eax                     ; eax = i + 1
        mov     [array + ecx*4], eax    ; array[i] = i + 1
        inc     ecx                     ; i++
        cmp     ecx, 100
        jl      fill_loop               ; repeat while i < 100

        ; ---- loop 2: sum += array[i] ----
        mov     ebx, 0                  ; sum = 0
        mov     ecx, 0                  ; i = 0
sum_loop:
        add     ebx, [array + ecx*4]    ; sum += array[i]
        inc     ecx                     ; i++
        cmp     ecx, 100
        jl      sum_loop                ; repeat while i < 100

        ; ---- print result ----
        mov     eax, msg
        call    print_string
        mov     eax, ebx                ; print_int prints eax
        call    print_int
        call    print_nl

        popa
        mov     eax, 0
        ret