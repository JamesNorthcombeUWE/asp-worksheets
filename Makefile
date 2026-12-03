all: src/task1 src/task1_2 src/task2_c src/task2_sum src/task2_range src/task2_welcome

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

# task 2: C control structures translated (book section 2.2)
src/task2_c.o: src/task2_c.asm src/asm_io.inc
	nasm -f elf -I src/ src/task2_c.asm -o src/task2_c.o

src/task2_c: src/driver.o src/task2_c.o src/asm_io.o
	gcc -m32 src/driver.o src/task2_c.o src/asm_io.o -o src/task2_c

# task 2: sum array 1..100
src/task2_sum.o: src/task2_sum.asm src/asm_io.inc
	nasm -f elf -I src/ src/task2_sum.asm -o src/task2_sum.o

src/task2_sum: src/driver.o src/task2_sum.o src/asm_io.o
	gcc -m32 src/driver.o src/task2_sum.o src/asm_io.o -o src/task2_sum

# task 2: sum a user-chosen range
src/task2_range.o: src/task2_range.asm src/asm_io.inc
	nasm -f elf -I src/ src/task2_range.asm -o src/task2_range.o

src/task2_range: src/driver.o src/task2_range.o src/asm_io.o
	gcc -m32 src/driver.o src/task2_range.o src/asm_io.o -o src/task2_range

# task 2: welcome message
src/task2_welcome.o: src/task2_welcome.asm src/asm_io.inc
	nasm -f elf -I src/ src/task2_welcome.asm -o src/task2_welcome.o

src/task2_welcome: src/driver.o src/task2_welcome.o src/asm_io.o
	gcc -m32 src/driver.o src/task2_welcome.o src/asm_io.o -o src/task2_welcome

clean:
	rm -f src/*.o src/task1 src/task1_2 src/task2_c src/task2_sum src/task2_range src/task2_welcome

.PHONY: all clean