%include "asm_io.inc"

segment .data
        prompt1 db      "Enter start of range (1-100): ", 0
        prompt2 db      "Enter end of range (1-100): ", 0
        errmsg  db      "Error: range must satisfy 1 <= start <= end <= 100", 0
        msg1    db      "Sum from ", 0
        msg2    db      " to ", 0
        msg3    db      " is: ", 0

segment .bss
        array       resd    100         ; 100 x 4-byte integers
        range_start resd    1
        range_end   resd    1
        result      resd    1

segment .text
        global  asm_main
asm_main:
        pusha

        ; ---- fill array[i] = i + 1 (same as task2_sum) ----
        mov     ecx, 0
fill_loop:
        mov     eax, ecx
        inc     eax
        mov     [array + ecx*4], eax
        inc     ecx
        cmp     ecx, 100
        jl      fill_loop

        ; ---- read the range ----
        mov     eax, prompt1
        call    print_string
        call    read_int
        mov     [range_start], eax
        mov     eax, prompt2
        call    print_string
        call    read_int
        mov     [range_end], eax

        ; ---- validate: 1 <= start <= end <= 100 ----
        mov     eax, [range_start]
        mov     ebx, [range_end]
        cmp     eax, 1
        jl      error                   ; start < 1
        cmp     ebx, 100
        jg      error                   ; end > 100
        cmp     eax, ebx
        jg      error                   ; start > end

        ; ---- sum array[start-1] .. array[end-1] ----
        mov     ecx, eax
        dec     ecx                     ; index = start - 1 (array is 0-based)
        mov     edx, 0                  ; sum = 0
sum_loop:
        add     edx, [array + ecx*4]
        inc     ecx
        cmp     ecx, ebx                ; last index is end-1, so stop when ecx = end
        jl      sum_loop
        mov     [result], edx

        ; ---- print "Sum from X to Y is: Z" ----
        mov     eax, msg1
        call    print_string
        mov     eax, [range_start]
        call    print_int
        mov     eax, msg2
        call    print_string
        mov     eax, [range_end]
        call    print_int
        mov     eax, msg3
        call    print_string
        mov     eax, [result]
        call    print_int
        call    print_nl
        jmp     done                    ; skip the error message

error:
        mov     eax, errmsg
        call    print_string
        call    print_nl

done:
        popa
        mov     eax, 0
        ret