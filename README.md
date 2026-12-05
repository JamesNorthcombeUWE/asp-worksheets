# Advanced Systems Programming – Worksheet 1: An Echo of Assembler

**Name:** James Northcombe
**Collaborators:** None

## Contents
- [Building and running](#building-and-running)
- [Setup](#setup)
- [Task 1 – First assembler programs](#task-1--first-assembler-programs)
- [Task 2 – Loops and conditionals](#task-2--loops-and-conditionals)
- [Task 3 – Makefile](#task-3--makefile)
- [Reflection](#reflection)
- [Key terms](#key-terms)
- [Use of AI](#use-of-ai)
- [References](#references)

## Building and running
Everything is built on `csctcloud.uwe.ac.uk`, from the main repo folder:

```bash
make          # build all the programs
make clean    # delete the build files so everything rebuilds next time
./src/task1   # run one of the programs
```

How the repo is laid out:
```
asp-worksheets/
├── Makefile
├── README.md
├── images/          screenshots for this README
└── src/
    ├── asm_io.asm, asm_io.inc   input/output library from Blackboard
    ├── driver.c                 small C program that calls my assembly
    ├── task1.asm, task1_2.asm
    └── task2_c.asm, task2_sum.asm, task2_range.asm, task2_welcome.asm
```

The worksheet's diagram puts the Makefile inside `src/`, but Task 3 says to put it in the main folder, so that's where it is.

## Setup
The server only lets you log in with an SSH key, not a password, so my first `ssh` attempt failed with `Permission denied (publickey)`. To fix it I:
1. logged in once through Azure using my UWE account (`az login`, then `az ssh vm --ip csctcloud.uwe.ac.uk`)
2. added my PC's public key to `~/.ssh/authorized_keys` on the server, so plain `ssh` works from then on
3. made a second key on the server and added it to GitHub, so I can push from the server

I edit code in VS Code connected to the server over SSH, so everything runs on csctcloud.

## Task 1 – First assembler programs

### How the C and assembly fit together
My assembly doesn't run on its own. A small C program, `driver.c`, has the `main` function and calls my assembly function `asm_main`:
```c
int __attribute__((cdecl)) asm_main( void );
```
This line tells C that `asm_main` exists in another file. `cdecl` is the standard rule for how functions pass values: the return value goes back in the `eax` register. That's why every program finishes like this:
```nasm
        popa            ; put all the registers back how they were
        mov     eax, 0  ; return 0, meaning "no error"
        ret             ; go back to main in driver.c
```
`pusha` at the start saves all the registers and `popa` at the end restores them, so I don't mess up anything the C code was using.

**Building happens in two stages:**
1. **Assemble or compile** each file into an *object file* (`.o`): machine code that isn't a full program yet.
2. **Link** the object files into one program. Linking joins things up: `main`'s call to `asm_main` gets connected to my code, and my calls to `print_int` get connected to `asm_io`.

`-m32` is needed because the server is 64-bit but we're writing 32-bit code.

### task1.asm – adding two numbers stored in memory (slide 18)
**What it does:** adds two numbers stored in the memory (15 and 6) and prints the result (21)

```nasm
segment .data
        integer1    dd  15      ; a 4-byte number set to 15
        integer2    dd  6
segment .bss
        result      resd 1      ; space for one 4-byte number

        mov     eax, [integer1]     ; load 15 into eax
        add     eax, [integer2]     ; eax = 15 + 6
        mov     [result], eax       ; store 21 in result
        call    print_int           ; print whatever is in eax
```
- `.data` is for variables that start with a value. `.bss` is for space that gets filled in later.
- **Square brackets mean "the value stored at this address".** `integer1` on its own is just the address.
- The code on the slide had no `ret` at the end. Without it, the CPU would carry on running whatever comes after my function in memory, so I added it.

![Task 1 output](images/task1_output.png)

### task1_2.asm – reading two numbers from the keyboard (slide 22)
**What it does:** asks for two numbers and prints "The sum of X and Y is: Z".

```nasm
        mov     eax, msg1           ; the ADDRESS of the message
        call    print_string
        call    read_int            ; the number typed comes back in eax
        mov     [integer1], eax     ; save it
        ...
        mov     eax, [integer1]     ; the VALUE saved there
        call    print_int
```
The main idea is **address vs value**:
- `print_string` needs to know *where* the text is, so it gets `msg1` (no brackets).
- `print_int` needs the actual *number*, so it gets `[integer1]` (with brackets).

Each message ends in `, 0`. That zero byte marks the end of the text, so `print_string` knows where to stop.

**Tested:** 4 and 4 gave "The sum of 4 and 4 is: 8", and 6 and 7 (lol) gave 13 (bottom of the Task 1 screenshot above).

![task1_2 output](images/task1_2_output.png)

## Task 2 – Loops and conditionals
The worksheet says "translate the following C programs", but there aren't any programs after it in the PDF. It points to sections 2.2–2.3 of *PC Assembly Language*, so I translated the C examples from there.

**The main idea for this whole task:** assembly has no `if` or `for`. Everything is built from two steps:
1. `cmp a, b` compares two values. It works out `a - b`, throws the answer away, and sets **flags** (e.g. the zero flag is set if they were equal).
2. A **jump** looks at the flags and either jumps to a label or carries on to the next line.

### task2_c.asm – C examples from the book
**Example 1:** `if (n == 0) ebx = 1; else ebx = 2;`
```nasm
        cmp     eax, 0
        jz      thenblock1      ; if equal (zero flag set), jump to the "then" part
        mov     ebx, 2          ; otherwise this is the "else" part
        jmp     next1           ; skip over the "then" part
thenblock1:
        mov     ebx, 1          ; the "then" part
next1:
```
The `jmp next1` matters. Without it, after doing the else part the code would carry straight on into the then part too.

**Example 2:** `if (n >= 5) ...` works the same way but uses `jge` ("jump if greater or equal"). `jge` is for **signed** numbers, so negatives work properly. The book shows how messy this is with only the basic flag jumps, and `jge` does it in one instruction.

**Example 3:** `for (i = 10; i > 0; i--) sum += i;`
```nasm
        mov     eax, 0          ; sum = 0
        mov     ecx, 10         ; i = 10
loop_start:
        add     eax, ecx        ; sum += i
        loop    loop_start      ; i--, and go back if i isn't 0 yet
```
`loop` is a special instruction: it takes 1 off `ecx` and jumps back if `ecx` isn't zero. That's exactly a countdown loop.

**Section 2.3 – general patterns.** The book's pattern is to jump *away* when the condition is **false**, so the code underneath only runs when it's true.

**Example 4 – if with no else:** `if (n < 0) n = -n;`
```nasm
        cmp     eax, 0
        jge     endif4          ; n < 0 is false -> skip
        neg     eax             ; then block
endif4:
```

**Example 5 – while (tested at the top):**
```nasm
while5:
        cmp     ecx, 0
        jle     endwhile5       ; i > 0 is false -> leave
        inc     ebx
        dec     ecx
        jmp     while5
endwhile5:
```

**Example 6 – do-while (tested at the bottom):**
```nasm
do6:
        inc     ebx
        dec     ecx
        cmp     ecx, 0
        jg      do6             ; i > 0 is true -> go again
```

The difference shows when n = 0: the **while** loop checks first and never runs (count = 0), but the **do-while** runs once before checking (count = 1).

**Testing:**

| Input | Ex 1 | Ex 2 | Ex 3 | Ex 4 (abs) | Ex 5 (while) | Ex 6 (do-while) |
|---|---|---|---|---|---|---|
| 0 | 1 | 2 | 55 | 0 | 0 | 1 |
| 3 | 2 | 2 | 55 | 3 | 3 | 3 |
| 5 | 2 | 1 | 55 | 5 | 5 | 5 |
| -1 | 2 | 2 | 55 | 1 | 0 | 1 |

I tested 5 because it's exactly on the boundary of `>= 5`, -1 to check negative numbers are handled correctly, and 0 to show the difference between the while and do-while loops.

![task2_c tests](images/task2_c.png).

### task2_welcome.asm – name and welcome message
**What it does:** asks for your name and a number. If the number is between 51 and 99, it prints "Welcome, <name>" that many times. Otherwise it prints an error.

**Reading the name:** the library has no way to read a whole word, so I read **one character at a time** until the user presses Enter:
```nasm
read_loop:
        call    read_char           ; get one character (into al)
        cmp     al, 10
        je      end_read            ; 10 is the Enter key, so stop
        cmp     ebx, 63
        jge     read_loop           ; buffer full: ignore extra letters
        mov     [name + ebx], al    ; store the letter at position ebx
        inc     ebx                 ; move to the next position
        jmp     read_loop
end_read:
        mov     byte [name + ebx], 0    ; add the 0 that marks the end
```
- `name` is 64 bytes of space (`resb 64`). Characters are 1 byte each, so I use `resb` here, not `resd`.
- The `cmp ebx, 63` check stops a very long name writing past the end of the space.
- Adding the 0 at the end turns it into a proper string that `print_string` can print.

**Checking the number:** `jle` sends anything 50 or below to an error, and `jge` sends anything 100 or above to an error.

**The welcome loop** counts down: `dec ecx` takes 1 off, and `jnz` ("jump if not zero") goes round again until it reaches 0.

| Name | Number | Expected | Result |
|---|---|---|---|
| James | 51 | 51 welcome lines (lowest valid) | ✔ |
| James | 99 | 99 welcome lines (highest valid) | ✔ |
| James | 50 | error: too small (just outside) | ✔ |
| James | 100 | error: too big (just outside) | ✔ |
| James Northcombe | 75 | name with a space works | ✔ |

![Welcome – valid](images/task2_welcome_valid.png)
![Welcome – 99 counted](images/task2_welcome_99.png)
![Welcome – number too small](images/task2_welcome_error_small.png)
![Welcome – number too big](images/task2_welcome_error_big.png)

### task2_sum.asm – array of 1 to 100
**What it does:** fills an array with 1 to 100, adds it all up, and prints 5050.

```nasm
segment .bss
        array   resd    100         ; space for 100 numbers, 4 bytes each

fill_loop:
        mov     eax, ecx
        inc     eax                     ; eax = i + 1
        mov     [array + ecx*4], eax    ; array[i] = i + 1
        inc     ecx                     ; i++
        cmp     ecx, 100
        jl      fill_loop               ; keep going while i < 100
```
**Finding element i:** `[array + ecx*4]` means start at the beginning of the array and move forward i × 4 bytes. It's × 4 because each number takes up 4 bytes. So element 0 is at `array + 0`, element 1 at `array + 4`, and so on.

A second loop with the same shape adds each element into `ebx`.

**Tested:** the answer was 5050, which matches the maths formula n(n+1)/2 = 100 × 101 / 2.

![Array sum](images/task2_sum.png)

### task2_range.asm – sum of a range the user chooses
**What it does:** same as `task2_sum`, but asks for a start and end and only adds those numbers.

**Checking the range is valid** (1 ≤ start ≤ end ≤ 100). Each check jumps to the error message if it fails:
```nasm
        cmp     eax, 1
        jl      error           ; start is less than 1
        cmp     ebx, 100
        jg      error           ; end is more than 100
        cmp     eax, ebx
        jg      error           ; start is after end
```
**Counting from 1 vs 0:** the user thinks of the first number as 1, but the array starts at position 0. So I do `dec ecx` to take 1 off before using it as a position.

| Start | End | Expected | Result |
|---|---|---|---|
| 1 | 100 | 5050 (whole array) | ✔ |
| 1 | 10 | 55 | ✔ |
| 50 | 50 | 50 (just one number) | ✔ |
| 0 | 10 | error (start too small) | ✔ |
| 10 | 5 | error (start after end) | ✔ |
| 1 | 101 | error (end too big) | ✔ |

![Range sum](images/task2_range.png)

## Task 3 – Makefile
**What it does:** builds all the programs with one command, `make`, and only rebuilds the parts that have changed.

A Makefile is a list of **rules**. Each rule says what to build, what it needs, and how to build it:
```make
src/task1.o: src/task1.asm src/asm_io.inc
	nasm -f elf -I src/ src/task1.asm -o src/task1.o
```
- **Target** (before the colon): the file to make, `task1.o`
- **Prerequisites** (after the colon): the files it's made from
- **Recipe** (the indented line, which must start with a Tab): the command that makes it

Each program has two rules: one turns its `.asm` into a `.o`, and one links that with `driver.o` and `asm_io.o` to make the program.

**Why it's better than typing commands:** `make` checks file dates and only rebuilds something if one of the files it needs has changed. When I added `task2_range`, running `make` rebuilt only that program and skipped all the others.

Other parts:
- `all` is first, so plain `make` builds every program.
- `clean` deletes the build files.
- `.PHONY` marks `all` and `clean` as commands rather than real files.
- `-I src/` tells NASM to look in `src/` for `asm_io.inc`, because `make` runs from the main folder.

![make output](images/makefile_build.png)

**The warnings when linking** are harmless. They appear because modern gcc expects programs that can be loaded anywhere in memory, but my code uses fixed memory addresses like `[integer1]`. The programs still build and run correctly.

## Reflection
- **Address vs value** was the main thing I learned in Task 1. Getting `msg1` and `[msg1]` mixed up passes the wrong thing to the print routines.
- **Every `if` and loop is just compare + jump.** Writing them by hand showed me what a compiler does with C code.
- **Problems I had:**
  - logging in to the server, which needed an SSH key set up through Azure
  - a Makefile edit where I pasted new rules into the middle of another rule, which split it up; I fixed it by keeping each target directly above its own command
  - forgetting to save the Makefile, so `make` said there was nothing to do
- **How I tested:** normal values, values exactly on the edges (50/51 and 99/100 for the welcome, 0 and 101 for the range), invalid input, and negative numbers.
- **What I'd improve:** the welcome program could ask again instead of exiting on a bad number, and `read_int` doesn't notice if you type letters instead of a number.

## Key terms
| Term | Meaning |
|---|---|
| Register | A small, very fast storage slot inside the CPU (`eax`, `ebx`, `ecx`, `edx`, ...) |
| `[x]` | The value stored at address `x` |
| `db` / `dd` | Define a byte / a 4-byte doubleword with a starting value |
| `resb` / `resd` | Reserve empty space: bytes / doublewords |
| `cmp` | Compares two values by subtracting them and setting flags; the result isn't kept |
| Flags | Bits set by `cmp` and arithmetic, e.g. the zero flag means "result was 0" |
| `jz`/`je`, `jl`, `jg`, `jge`, `jle` | Conditional jumps that check the flags |
| `jmp` | Always jumps |
| Object file (`.o`) | Machine code for one source file, not yet a full program |
| Linking | Joining object files into one program and connecting calls between them |
| Null terminator | The 0 byte at the end of a string that marks where it stops |

## Use of AI
I used Claude to help me with this worksheet. It explained the assembler concepts, wrote some of the code for Task 2 and the Makefile for Task 3, and drafted this README, which I edited. I built and tested every program myself, and went through the code to make sure I understand how it works.

## References
Anthropic (2026) *Claude* [Large language model]. Available at: https://claude.ai (Accessed: 3 December 2026).

Carter, P.A. (2006) *PC Assembly Language*. Available at: http://pacman128.github.io/pcasm/ (Accessed: 3 December 2026).

Gaster, B.R. (2026) *Assembler Introduction* [Lecture slides]. UFCFWK-15-2 Advanced Systems Programming. University of the West of England.

Gaster, B.R. (2026) *Worksheet 1: An Echo of Assembler*. UFCFWK-15-2 Advanced Systems Programming. University of the West of England.

GNU (no date) *GNU Make Manual*. Available at: https://www.gnu.org/software/make/manual/ (Accessed: 3 December 2026).