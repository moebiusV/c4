<!-- web-nav-top -->
[← Chapter 18 — Porting a C Program](14a-porting.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 19 — Binary Formats, Dynamic Linking, and Memory Protection →](14c-formats-linking.html)

---
<!-- /web-nav-top -->

# Chapter 1 — How Source Code Becomes a Running Program

*The question: how does the text I typed become a program that runs?*

You type a text file, you give one command, and something runs. Between the two lies the most useful story in the trade, and it is the thread this book hangs on. Here **a program that runs** means an **executable binary**: a file of machine instructions that the processor runs directly. The other way is to keep your text as it is and have another program, an **interpreter**, read it and carry it out as it goes, which is how the shell runs a script. There the processor is running the interpreter, never your code. A compiled program has been translated once, in advance, and needs no translator standing by.

A nod to the other way. Nothing in a language settles which way it must be run, and an interpreted C4 is possible. C is the witness: **TCC**, the Tiny C Compiler, translates so fast that `tcc -run hello.c` runs a C file as if it were a script, and a first line of `#!/usr/bin/tcc -run` makes it one. Underneath it is still compiling, to machine code held in memory and never written to a file, so it is an interpreter in how it feels and a compiler in what it does. A true interpreter for C also exists: Robert Swierczek's **c4**, "C in four functions", about 500 lines that compile a small part of C into instructions for an imaginary processor and carry them out, and it can run its own source; despite the name, it is unrelated to the C4 of this book. This chapter takes the road that leaves a binary behind.

Here is the whole road:

```text
source  main.c, square.c, fast.S
   |    compiler
assembly  main.s, square.s
   |    assembler
object files  main.o, square.o, fast.o ----> ar ----> archive  libx.a
   |                                                     |
   |    linker  <----------------------------------------+
   |       |  `---> shared library  libx.so
executable  prog  (an "executable binary")
   |    kernel, then the dynamic loader, then crt0
your main() is running
```

Every step leaves a file you can look inside, and every tool in this chapter is for looking. The pieces fit because they obey one agreement about names, registers and memory, the **ABI**.

## §1.1 — From Source to Program

Here is a program in two files.

```c
/* main.c */
int square(int x);
int total = 0;

int main(void)
{
    total = square(7);
    return total != 49;
}
```

```c
/* square.c */
int square(int x)
{
    return x * x;
}
```

Four things happen on the way from these files to a running program. The **compiler** turns each file, alone, into assembly language. The **assembler** turns that into machine code, in an **object file** ending in `.o`. The **linker** joins the object files into one program. The **loader**, part of the operating system, puts the program in memory and starts it.

```text
$ cc -c main.c square.c      # compile and assemble: main.o, square.o
$ cc main.o square.o -o prog # link
$ ./prog                     # load and run
```

The command `cc` is a driver that runs the others for you.

## §1.2 — Inside a .o File

An object file is a few blocks of bytes, called **sections**, and some notes about them. The three that matter first:

| Section | Holds |
|---|---|
| `.text` | machine instructions |
| `.data` | variables that start with a value other than zero |
| `.bss` | variables that start as zero; only their size is stored |

Among the notes is the **symbol table**, the list of names. `nm` prints it:

```text
$ nm main.o
0000000000000000 T main
                 U square
0000000000000000 B total
$ nm square.o
0000000000000000 T square
```

`T` means the name is defined here, in the code. `B` means it is defined in `.bss`. `U` means **undefined**: `main.o` uses `square` and does not have it.

The compiler did not know where `square` or `total` would end up, so it left holes in the instructions and wrote down where they are. Each such note is a **relocation**:

```text
$ readelf -r main.o          # trimmed
  Offset   Type             Name
  000e     R_X86_64_PLT32   square - 4
  0014     R_X86_64_PC32    total - 4
```

At byte `000e` of the code goes the way to `square`; at `0014`, the way to `total`. (The types say how to compute the number, and they differ from one processor to another.)

## §1.3 — From a .S File to a .o File

Assembly language is where the mapping can be seen with nothing in between. Each **directive** (a line beginning with a dot) says where the following bytes go, each instruction becomes bytes, and each label becomes a name for a place. A file ending in `.S` is passed through C's preprocessor first; one ending in `.s` goes straight to the assembler.

```text
        .text
        .globl  square
square:
        movl    %edi, %eax
        imull   %edi, %eax
        incl    calls(%rip)
        ret

        .globl  cube
cube:
        pushq   %rbx
        movl    %edi, %ebx
        call    square
        imull   %ebx, %eax
        popq    %rbx
        ret

        .data
        .globl  limit
limit:
        .long   100

        .bss
calls:
        .zero   4
```

| In the source | In the object file |
|---|---|
| `.text`, `.data`, `.bss` | the section that receives what follows |
| an instruction | its bytes, appended to `.text` |
| `.long 100` | four bytes in `.data` |
| `.zero 4` | four bytes of `.bss`: only the size is recorded |
| a label, `square:` | a symbol: a name, a section and a distance from its start |
| `.globl square` | other files may use the name |
| a label without `.globl` | a local symbol, seen only in this file |

```text
$ cc -c demo.S
$ nm demo.o
0000000000000000 b calls
000000000000000c T cube
0000000000000000 D limit
0000000000000000 T square
```

The capital letters are the global names and the small `b` is the local one. Now the instructions, read back out of the object file:

```text
$ objdump -d demo.o          # trimmed
0000000000000000 <square>:
   0:	89 f8                	mov    %edi,%eax
   2:	0f af c7             	imul   %edi,%eax
   5:	ff 05 00 00 00 00    	incl   0x0(%rip)        # b <square+0xb>
   b:	c3                   	ret

000000000000000c <cube>:
   c:	53                   	push   %rbx
   d:	89 fb                	mov    %edi,%ebx
   f:	e8 00 00 00 00       	call   14 <cube+0x8>
  14:	0f af c3             	imul   %ebx,%eax
  17:	5b                   	pop    %rbx
  18:	c3                   	ret
```

Look at the zeros in `incl` and in `call`. Those are the holes, and each has its relocation:

```text
$ readelf -r demo.o          # trimmed
  Offset   Type             Name
  0007     R_X86_64_PC32    .bss - 4
  0010     R_X86_64_PLT32   square - 4
```

The counter `calls` is local, so its relocation names the start of `.bss`. `square` is global, so the call is left for the linker even though the function is in the same file: a shared library might have to let another `square` take its place.

A C compiler can show you the same road. `cc -S square.c` stops at the assembly, and you can read what it wrote, which is a great help in debugging.

In principle every compiled language does this: it turns its source into assembly, the assembly becomes `.o` files, and everything from there on is the same for all of them: archives, shared libraries, the linker and the loader. That is why a program can be built from C, C4, Fortran and hand-written assembly together. (Modern compilers skip the assembly file and write the `.o` directly. The result is the same kind of file, and the assembly is still there for the asking, with `-S`, when you need to see what the compiler did.) What the languages must still agree on is how to call one another, which is the ABI.

## §1.4 — What the Linker Does

The linker does three things. It gathers the sections of the same kind from all the object files, all the `.text` together, all the `.data` together. It finds, for every undefined name, the one file that defines it. Then it fills in the holes, now that everything has an address.

Its two famous complaints come from the second step:

```text
$ cc main.o -o prog
main.c:(.text+0xe): undefined reference to `square'

$ cc main.o square.o dup.o -o prog    # dup.c defines square too
multiple definition of `square'
```

The linker knows names and nothing else. It cannot tell that two files disagree about what `square` takes.

## §1.5 — Archives: ar and .a Files

A library of a hundred object files would be tiresome to list. **`ar`** packs them into one file, an **archive**, ending in `.a`, with an index of which member defines which name. It does not compress and does not link. It is older than most things that use it.

```text
$ ar rcs libsq.a square.o    # r: put in, c: create, s: index
$ ar t libsq.a               # what is inside
square.o
$ nm -s libsq.a              # trimmed
Archive index:
square in square.o
```

A `.a` file is a **static library**. The linker does not take all of it. It takes only the members that define a name still wanted at that moment, and it reads the command line from left to right. So order matters:

```text
$ cc libsq.a main.o -o prog  # nothing is wanted yet when libsq.a is read
undefined reference to `square'
$ cc main.o libsq.a -o prog  # right: who needs comes before who supplies
```

## §1.6 — Shared Libraries: .so, and How It Differs From .o

A **shared object**, ending in `.so`, is also built from object files, and it is not one of them.

```text
$ cc -fPIC -shared square.c -o libsq.so
$ cc main.o -L. -lsq -o prog
```

| | `.o` | `.a` | `.so` |
|---|---|---|---|
| What it is | one compiled file | a bag of `.o` files | a finished, linked library |
| Holes left | many | those of its members | a few, for the loader |
| Used | by the linker | by the linker | by the linker, then again at every start |
| In the program | copied in | the needed members copied in | not copied; only its name is recorded |

A `.o` is raw material. A `.so` has already been through the linker: its sections are merged, its internal holes filled, and it has a table of the names it offers to others. You cannot take it apart into the objects it came from.

## §1.7 — Why the Pieces Fit: The ABI

`main.o` and `square.o` were compiled separately. Neither compiler run saw the other file. Yet `main` puts 7 where `square` looks for it, and finds 49 where `square` left it. Nothing in the linker arranged that. Both obeyed the same **ABI** (Application Binary Interface): the rules for how compiled code meets compiled code. Its heart is the **calling convention**, which says where the arguments go, where the result comes back, and which **registers** (the processor's own few, fast storage cells) a function must hand back unchanged.

Ask the compiler for seven arguments and you can see it decide:

```c
long seven(long a, long b, long c, long d, long e, long f, long g);

long call(void)
{
    return seven(1, 2, 3, 4, 5, 6, 7);
}
```

```text
$ gcc -O2 -S seven.c        # x86-64 Linux; directives trimmed
call:
        subq    $16, %rsp
        movl    $6, %r9d
        movl    $5, %r8d
        movl    $4, %ecx
        pushq   $7
        movl    $3, %edx
        movl    $2, %esi
        movl    $1, %edi
        call    seven@PLT
        addq    $24, %rsp
        ret
```

Six arguments go in registers, in a fixed order, and the seventh goes on the **stack** (the region of memory where each running function keeps its own things). Compile the same file for Windows on the same processor and the answer changes: four go in registers, `rcx`, `rdx`, `r8` and `r9`, and three on the stack. The processor did not change. The agreement did.

| System | First arguments in | Result in | A function must preserve |
|---|---|---|---|
| PDP-11, V7 | none: all on the stack | `r0` | `r2` to `r5` |
| 32-bit x86, Unix | none: all on the stack | `eax` | `ebx`, `esi`, `edi`, `ebp` |
| x86-64, Linux and BSD | `rdi` `rsi` `rdx` `rcx` `r8` `r9` | `rax` | `rbx`, `rbp`, `r12` to `r15` |
| x86-64, Windows | `rcx` `rdx` `r8` `r9` | `rax` | `rbx`, `rbp`, `rdi`, `rsi`, `r12` to `r15` |
| 64-bit Arm | `x0` to `x7` | `x0` | `x19` to `x29` |
| RISC-V | `a0` to `a7` | `a0` | `s0` to `s11` |

The result register once did a trick of its own. In the oldest C on the PDP-11 a bare `return;` left `r0` alone, so a function that ended by calling another and returning bare passed that function's result to its caller. Volume 1 tells the story with the special forms.

The ABI says more than this: the size and alignment of every type, how a structure is laid out, how a large result is returned, how names are spelled in the symbol table, and how to ask the kernel for service. It is why a program can be built from several languages at once, and why an object file from one system is useless on another with the same processor. When the two sides disagree, the linker does not notice. What C4 does about that is Chapter 20.

## §1.8 — DWARF: The Map Back to the Source

Machine code has forgotten your line numbers, your variable names and your types. A debugger needs them back. Compile with `-g` and the compiler writes them down, in a format called **DWARF** (the name is a joke at ELF's expense), in sections of their own:

```text
$ gcc -g -c square.c
$ readelf -S square.o | grep -o '\.debug[a-z_]*' | sort -u
.debug_abbrev
.debug_aranges
.debug_info
.debug_line
.debug_line_str
.debug_str
$ objdump --dwarf=decodedline square.o      # trimmed
File name     Line number    Starting address
square.c                2                   0
square.c                3                 0xb
square.c                4                0x11
```

`.debug_line` says which instructions came from which line. `.debug_info` describes functions, variables and types, and where each variable lives while the program runs. None of it is executed, and `strip` removes it. On Linux and the BSDs it rides inside the ELF file or beside it; Apple's tools keep it in a separate `.dSYM` bundle; Microsoft's compiler uses a format of its own, in a `.pdb` file, while GCC on Windows puts DWARF into PE. Chapter 26 puts it to work.

## §1.9 — Running It

The linker's output is an **executable**, a file the kernel knows how to start. When the shell asks for it (the `execve` call), the kernel reads the headers at the front of the file, maps the code and data into a new memory image, and jumps to the **entry point** named there. For a dynamically linked program, the file also names a **dynamic loader**, which the kernel starts first; the loader brings in the shared libraries and fills the last holes.

The entry point is not `main`. It is `_start`, in the startup code called **crt0**, which was linked in without your asking. It collects the arguments and the environment from the stack, sets up the library, calls `main`, and hands the result to `exit`.

```text
$ readelf -h prog | grep Entry
  Entry point address:               0x1040
$ nm prog | grep -w '_start\|main'
0000000000001129 T main
0000000000001040 T _start
```

That is the road from source to running program. The startup code has a chapter of its own, Chapter 22, and Chapter 19 covers the deeper choices made along the way: object formats, static versus dynamic linking, memory protection, and foreign-language loading.

## §1.10 — What C4 Adds

C4 makes ordinary object files. A `pub` function is an ordinary symbol, and `nm`, `ar`, `ld` and the debuggers work on C4 output as they are.

```c4
pub define square(x i32) i32 {
    return x * x;
}
```

What C4 adds rides in sections of its own, which the linker carries along: above all, a record of what each function takes and how each structure is laid out. That is what the linker could not check in the example above, and it is the subject of Chapter 20. The tools for asking a finished program what is in it, and why, come in Chapter 25.

Now that you have seen the road from source to executable, Chapter 2 begins where working programs live: `libc4`, errors, and buffers.

<!-- web-nav-bot -->
---

[← Chapter 18 — Porting a C Program](14a-porting.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 19 — Binary Formats, Dynamic Linking, and Memory Protection →](14c-formats-linking.html)
<!-- /web-nav-bot -->
