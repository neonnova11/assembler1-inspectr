# Numeric Data Inspector

**Author:** <Asankhan Alan>  
**Course:** Assembly Programming, Assignment 1

## A. Project Overview

This assignment is an introduction to x86-64 assembly language using NASM. The Numeric Data Inspector is a small program (`src/numeric_inspector.asm`) that shows how data of different sizes is stored in memory, how it is moved between memory and CPU registers, and how the processor performs basic arithmetic.

The program does the following:

- declares variables of 1, 2, 4 and 8 bytes in `.data` and one constant with `equ`;
- loads them into 64-bit registers with `MOV` and `MOVZX`;
- stores the register values into reserved variables in `.bss`;
- performs addition, subtraction, multiplication, unsigned division (quotient and remainder) and one signed addition;
- stores every result in memory so it can be checked in the SASM debugger.

The program has no keyboard input or console output. Correctness is verified by inspecting registers and memory in the debugger.

## B. Environment and Program Structure

**Environment:** SASM IDE, NASM assembler, x86-64 mode (Build settings: Mode = x64, Assembler = NASM), Windows. NASM uses Intel syntax by default. The debugger inside SASM is GDB.

**Sections of the program:**

| Section | Purpose |
|---|---|
| `section .data` | Variables with initial values (`byte_value`, `word_value`, ..., `signed_number`). |
| `section .bss` | Uninitialized variables reserved with `resq` (`stored_*` and `result_*`). Their values are set while the program runs. |
| `section .text` | The executable instructions. |

**Entry point:** `global main` makes the label `main` visible to the linker, and `main:` marks where execution starts. SASM links the program through GCC, so the entry point is called `main` and not `_start`. The program ends with `xor rax, rax` (return code 0) and `ret`.

**Registers and memory:** Registers (`rax`, `rbx`, `rcx`, `rdx`, `r8`, `r9`) are small, very fast storage inside the CPU, and arithmetic is done in them. Memory (`.data` and `.bss` variables) is larger but slower, and it keeps values between operations. Instructions move data between the two, for example `mov rax, [first_number]` (memory to register) and `mov [result_add], rax` (register to memory). Square brackets mean "the value stored at this address".

## C. Data Representation

**Declared data:**

| Variable | Directive | Size | Value (hex) |
|---|---|---|---|
| `byte_value` | `db` | 1 byte | `0x2A` |
| `word_value` | `dw` | 2 bytes | `0x1234` |
| `dword_value` | `dd` | 4 bytes | `0x12345678` |
| `qword_value` | `dq` | 8 bytes | `0x1122334455667788` |
| `first_number` | `dq` | 8 bytes | `125` = `0x7D` |
| `second_number` | `dq` | 8 bytes | `8` = `0x8` |
| `signed_number` | `dq` | 8 bytes | `-37` = `0xFFFFFFFFFFFFFFDB` |

`MULTIPLIER equ 3` is a constant. It does not use memory: the assembler replaces the name `MULTIPLIER` with `3` at assembly time.

**Binary and hexadecimal examples:**

- `0x2A` = `0010 1010` binary = 42 decimal
- `0x1234` = `0001 0010 0011 0100` binary = 4660 decimal
- `125` = `0111 1101` binary = `0x7D`

**Signed representation:** Negative numbers use two's complement. For -37 in 64 bits: 37 is `0x25`, inverting all bits gives `0xFFFFFFFFFFFFFFDA`, and adding 1 gives `0xFFFFFFFFFFFFFFDB`. The result of `-37 + 8` is -29, which the debugger shows as `0xFFFFFFFFFFFFFFE3` in hex and `-29` in signed decimal.

**Little-endian representation of `qword_value`:** The value `0x1122334455667788` is stored in memory starting with the least significant byte:

| Address offset | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | `88` | `77` | `66` | `55` | `44` | `33` | `22` | `11` |

This was confirmed in GDB with `x/8xb &qword_value` (see screenshot below).

![Little-endian bytes of qword_value](docs/screenshots/04_little_endian.png)

## D. Implementation and Results

**Data transfer instructions:**

- `movzx rax, byte [byte_value]` and `movzx rbx, word [word_value]` copy a small value into a 64-bit register and fill the upper bits with zeros.
- `mov ecx, [dword_value]` loads 32 bits. Writing to a 32-bit register automatically clears the upper 32 bits of `rcx`, so this is also a zero extension.
- `mov rdx, [qword_value]`, `mov r8, [first_number]`, `mov r9, [second_number]` are full 64-bit loads.
- `mov [stored_byte], rax` and the similar lines store registers back into memory variables in `.bss`.

**Arithmetic instructions:**

- `add`, `sub` and `imul` work on `rax` and a memory operand, and the result is stored in `result_add`, `result_sub`, `result_mul`.
- For `div rbx` the dividend is the pair `rdx:rax`, so `rdx` is cleared with `xor rdx, rdx` first. After the division `rax` holds the quotient and `rdx` holds the remainder.
- The signed operation is `-37 + 8`, using `add` on the two's complement value.
- As an extra, `imul rax, rax, MULTIPLIER` multiplies 125 by the constant 3.

**Results:**

| Operation | Instruction | Expected | Actual |
|---|---|---|---|
| Addition | `ADD` | 133 | 133 |
| Subtraction | `SUB` | 117 | 117 |
| Multiplication | `IMUL` | 1000 | 1000 |
| Division, quotient | `DIV` | 15 | 15 |
| Division, remainder | `DIV` | 5 | 5 |
| Signed addition | `ADD` | -29 | -29 (`0xFFFFFFFFFFFFFFE3`) |
| Constant multiplication | `IMUL` | 375 | 375 |

**Screenshots:**

Registers after loading values (breakpoint before the first store):

![Registers](docs/screenshots/01_registers.png)

Stored values in memory match the originals (`x/6gx &stored_byte`). Note: the SASM Memory window uses "Smart" mode and shows `stored_qword` as a 32-bit number, so the full 64-bit value `0x1122334455667788` is confirmed with the GDB command.

![Stored values](docs/screenshots/02_stored.png)

Arithmetic results (Memory window, `x/7gd` and `x/7gx`):

![Results](docs/screenshots/03_results.png)

## E. Instructions to Assemble and Run

1. Install SASM.
2. Open **Settings → Build settings** and select Mode: **x64** and Assembler: **NASM**.
3. Open `src/numeric_inspector.asm` in SASM (File → Open).
4. Build and run with **Build → Build & Run**. The program finishes without output, which is expected.
5. To inspect results: set a breakpoint on the line `xor rax, rax`, start debugging, choose **Continue**, then open the Registers and Memory windows (Debug menu). Add variables such as `result_add` to the Memory window, or use the GDB command field, for example `x/7gd &result_add`.

## Data Representation Analysis

**1. Binary, decimal and hexadecimal.** They are different bases for writing the same number. Decimal uses 10 digits (0-9), binary uses 2 digits (0 and 1) and is how the CPU stores data, and hexadecimal uses 16 digits (0-9, A-F). One hex digit equals exactly 4 bits, which makes hex a compact way to read binary.

**2. 42 in binary and hex.** 42 = `101010` binary = `0x2A` hex.

**3. Sizes.** Byte = 8 bits, word = 16 bits, doubleword = 32 bits, quadword = 64 bits.

**4. Signed vs unsigned.** Unsigned integers represent only values from 0 upward, so an 8-bit unsigned value ranges from 0 to 255. Signed integers use the top bit as the sign and can be negative, so an 8-bit signed value ranges from -128 to 127. The same bits can mean different numbers depending on how they are interpreted.

**5. Two's complement.** To get a negative number, write the positive number in binary, invert all bits and add 1. For example, 37 = `0x25`, inverted `0xDA`, plus 1 gives `0xDB`, so -37 is `...FFDB`. The advantage is that the same `add` instruction works for both positive and negative numbers.

**6. Why little-endian.** In little-endian the least significant byte is stored at the lowest address. x86 uses it because it keeps the low part of a number at the same address regardless of its size, and arithmetic starts from the low byte, which suits the hardware. It is also a historical design choice of the Intel x86 family. For `qword_value = 0x1122334455667788` the bytes in memory are `88 77 66 55 44 33 22 11`.

**7. Register vs memory location.** A register is a small storage unit inside the CPU, very fast, with a fixed name and only a few of them. A memory location is a byte address in RAM, much slower to access, but there is a lot more of it. Most instructions work on registers, and memory is accessed with `[ ]`.

**8. What MOVZX does to a 64-bit register.** It copies a smaller value (8 or 16 bits) into the low part of the register and sets all remaining upper bits to zero. For example, `movzx rax, byte [byte_value]` gives `rax = 0x000000000000002A`.

**9. MOV vs MOVZX.** `MOV` copies a value of the same size and only changes the part of the register that matches the operand size. `MOVZX` takes a smaller source and a larger destination, and zero-extends the source to fill the destination.

10. Instruction pointer and general-purpose registers.** The instruction pointer (`rip`) holds the address of the next instruction to execute. The CPU fetches that instruction, executes it and moves `rip` forward. General-purpose registers (`rax`, `rbx`, `rcx`, `rdx`, `r8`-`r15`, and others) hold data, intermediate results and addresses used by instructions. For example, `div` uses `rax` and `rdx` for its dividend and returns the quotient and remainder there.

## F. Reflection

During this project, I learned more about Assembly language and how it works. I learned about registers and the `.data`, `.bss`, and `.text` sections. I also learned how to use instructions such as `mov`, `movzx`, and `div`. I understood that registers, memory, and instructions work together. Instructions can take data from memory into a register, perform calculations, and then save the result back to memory.

The work was sometimes difficult. I had problems with a duplicated `main` function, setting up SASM, and reading values in the debugger. I also had some errors in my code, but I tried to find and fix them. Assembly is very different from high-level languages like Python and C. In these languages, many things are simpler and can be done automatically. In Assembly, I have to do more things manually and pay attention to the size of the data. This project helped me understand how a computer works at a lower level.

