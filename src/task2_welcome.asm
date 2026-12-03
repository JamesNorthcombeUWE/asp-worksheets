%include "asm_io.inc"

segment .data
        name_prompt  db  "Enter your name: ", 0
        count_prompt db  "How many times should I welcome you? (51-99): ", 0
        welcome      db  "Welcome, ", 0
        too_small    db  "Error: the number must be greater than 50", 0
        too_big      db  "Error: the number must be less than 100", 0

segment .bss
        name    resb    64              ; buffer for up to 63 chars + null
        count   resd    1

segment .text
        global  asm_main
asm_main:
        pusha

        ; ---- read the name one character at a time ----
        mov     eax, name_prompt
        call    print_string
        mov     ebx, 0                  ; ebx = index into name buffer
read_loop:
        call    read_char               ; next character -> al
        cmp     eax, -1
        je      end_read                ; stop at end of input
        cmp     al, 10
        je      end_read                ; stop at newline (Enter)
        cmp     ebx, 63
        jge     read_loop               ; buffer full: skip extra chars
        mov     [name + ebx], al        ; name[i] = char
        inc     ebx
        jmp     read_loop
end_read:
        mov     byte [name + ebx], 0    ; null-terminate the string

        ; ---- read and check the count ----
        mov     eax, count_prompt
        call    print_string
        call    read_int
        mov     [count], eax
        cmp     eax, 50
        jle     small_error             ; count <= 50
        cmp     eax, 100
        jge     big_error               ; count >= 100

        ; ---- print the welcome count times ----
        mov     ecx, [count]
welcome_loop:
        mov     eax, welcome
        call    print_string
        mov     eax, name
        call    print_string
        call    print_nl
        dec     ecx                     ; one fewer to go
        jnz     welcome_loop            ; repeat until ecx reaches 0
        jmp     done

small_error:
        mov     eax, too_small
        call    print_string
        call    print_nl
        jmp     done

big_error:
        mov     eax, too_big
        call    print_string
        call    print_nl

done:
        popa
        mov     eax, 0
        ret