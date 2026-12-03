all: src/task1 src/task1_2

# shared pieces every program needs
src/asm_io.o: src/asm_io.asm src/asm_io.inc
	nasm -f elf -I src/ src/asm_io.asm -o src/asm_io.o

src/driver.o: src/driver.c
	gcc -m32 -c src/driver.c -o src/driver.o

# task 1
src/task1.o: src/task1.asm src/asm_io.inc
	nasm -f elf -I src/ src/task1.asm -o src/task1.o

src/task1: src/driver.o src/task1.o src/asm_io.o
	gcc -m32 src/driver.o src/task1.o src/asm_io.o -o src/task1

# task 1 part 2
src/task1_2.o: src/task1_2.asm src/asm_io.inc
	nasm -f elf -I src/ src/task1_2.asm -o src/task1_2.o

src/task1_2: src/driver.o src/task1_2.o src/asm_io.o
	gcc -m32 src/driver.o src/task1_2.o src/asm_io.o -o src/task1_2

clean:
	rm -f src/*.o src/task1 src/task1_2

.PHONY: all clean