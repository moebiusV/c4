<!-- web-nav-top -->
[← Chapter 21 — What C's Runtime and Library Do Today](17-c-today.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 23 — c4rt: What the Compiler Calls →](19-c4rt.html)

---
<!-- /web-nav-top -->

# Chapter 22 — Startup: crt0

*The rule: nothing runs that you cannot see.*

**Startup code** is whatever runs between the kernel starting your program and your `main` beginning.

## §22.1 — The Shape of a Program

```c
/* Standard C */
int main(int argc, char **argv);
```
```c4
// C4
pub define main(args [][]u8, env [][]u8) Status {
    return 0;
}
```

C gives you `argv`, an array of pointers to strings that each end in a zero byte, and a separate count. C4 gives you a slice of slices: each argument carries its own length, and so does the list. They are slices of bytes (`u8`), not of text, because the kernel does not promise that an argument is valid **UTF-8** (today's way of encoding every written language in bytes, of which your ASCII is the first 128 characters). Turning bytes into text is a checked step that can fail.

`Status` is the program's verdict on itself, zero for success. The system keeps only eight bits of it, so C's `return 256;` reports success. In C4 `Status` is a `u8` and 256 does not compile. `exit` has the type `never`: the compiler knows that nothing follows it.

## §22.2 — Reading the Arguments

Here is the usual first program that uses them: print each argument and its length.

```c
#include <stdio.h>
#include <string.h>
int main(int argc, char **argv)
{
    for (int i = 1; i < argc; i++)
        printf("%zu %s\n", strlen(argv[i]), argv[i]);
    return 0;
}
```

```c4
pub define main(args [][]u8) Status {
    var i usize := 1;
    while (i < args.len) {
        out_put_u64(args[i].len);    // no search needed
        out_put(" ");
        out_put(args[i]);
        out_put("\n");
        i += 1;
    }
    return 0;
}
```

`strlen` walks the string to find its end, each time it is asked. A slice already knows. In a program that asks often, over long strings, that difference has turned a second's work into an hour's.

## §22.3 — Nothing Before, Nothing After

No C4 function runs before `main`. Global values are constants, filled in when the program is built. (Constructors inside C libraries you link still run, because those libraries depend on them.)

No C4 function runs after `main` either. There is no `atexit` list and no hidden flush. A buffered writer is a value your program holds, and the compiler refuses a program that can forget it (Chapter 2). The lost output and the doubled output both disappear.

## §22.4 — What Startup Keeps

The table the kernel passes, called the **auxiliary vector**, is something C reads and throws away. C4 keeps it as typed values:

```c4
let page usize := runtime.auxv.page_size;
let seed [16]u8 := runtime.auxv.random;
```

It holds the size of a memory **page** (the unit in which the kernel hands out memory), which optional instructions the processor has, sixteen random bytes fresh for each run, and where to find the **vDSO**, a sliver of kernel code mapped into your program so that reading the clock need not enter the kernel.

## §22.5 — Only the Steps You Need

| Step | Done only when |
|---|---|
| Adjusting addresses at load | the program may be loaded anywhere |
| Private variables for threads | the program has some |
| Planting the canary | stack protection is switched on |
| Building `args` and `env` | `main` asks for them |
| Running C's constructors | a C library has some |

A `main` that takes nothing and returns a constant needs a handful of instructions before it and one request to the kernel after it. A PDP-11 programmer would call that normal.

## §22.6 — A Program With No C Library, by Hand

To see what the crt does, do without it once. This is a whole Linux program for 64-bit Intel processors, built with `gcc -nostdlib -static`:

```c
static long sys3(long n, long a, long b, long c)
{
    long r;
    __asm__ volatile ("syscall" : "=a"(r)
        : "a"(n), "D"(a), "S"(b), "d"(c)
        : "rcx", "r11", "memory");
    return r;
}
void _start(void)
{
    sys3(1, 1, (long)"hi\n", 3);   /* 1 is write */
    sys3(60, 0, 0, 0);             /* 60 is exit */
    __builtin_unreachable();
}
```

Look at what had to be written by hand: the numbers of the two system calls, which differ from one processor to another; which register takes which argument; and which registers the kernel destroys. Get the last wrong and the program works until the compiler is upgraded.

In C4 the same program is the ordinary one, built for `rt(c4)`:

```c4
pub define main() Status {
    out_put("hi\n");
    return 0;
}
```

**From 1979:** the first listing is your `trap` instruction with its arguments following it, in new clothes.

## §22.7 — Your Own First Instruction: start

Sometimes you want the very first instruction. Define `start`:

```c4
define start() {
    asm (x86_64) {
        mov eax, 231;     // the exit_group system call
        xor edi, edi;     // status 0
        syscall;
    }
}
```

This is a whole program. The kernel enters `start` where it would have entered `_start`, and the compiler puts **nothing** in front of what you wrote: no **prologue** (the instructions a function normally begins with, to make its stack frame), no copying of arguments, no pushes, no pops. Your first instruction is the machine's first instruction.

The price of "nothing" is that there is nothing to stand on. The body holds assembly only. There is no caller, so you cannot return. Run off the end and the processor carries on into whatever bytes come next.

**Does C do this?** Not in the standard. GCC and Clang offer `__attribute__((naked))`, a function with no prologue, whose body may safely hold only basic assembly. It is an extension, it is not available on every processor, and it may not be quite naked: the GCC on our desk still opens it with an `endbr64` instruction of its own.

### What you take over

| crt0 does this | Without it |
|---|---|
| Lines up the stack | code using wide registers crashes |
| Finds the arguments and environment | you have none |
| Calls `exit` when `main` returns | the program runs into the weeds |
| Runs C's constructors and `atexit`, sets up thread storage | none of it happens |
| Clears `.bss`, copies `.data` (bare metal only) | your globals hold garbage |

Under Linux the kernel has already cleared `.bss` (the globals that start at zero). On bare metal nobody has.

### Arguments and a clean exit

On 64-bit Intel Linux the kernel enters with the argument count at the top of the stack, the argument pointers above it, then a zero, then the environment.

```c4
pub define run(argc usize, argv usize, envp usize) u8 {
    return 0;
}

define start() {
    asm (x86_64) {
        xor  ebp, ebp;              // marks the outermost frame, for debuggers
        mov  rdi, [rsp];            // argc
        lea  rsi, [rsp+8];          // argv
        lea  rdx, [rsi+rdi*8+8];    // envp
        and  rsp, -16;              // line up the stack
        call run;
        movzx edi, al;              // its result is the exit status
        mov  eax, 231;
        syscall;
    }
}
```

Note the `call`. A function expects to be entered by one, which pushes eight bytes of return address onto a stack that was a multiple of sixteen. Use `jmp` instead and `run` finds the stack eight bytes out. For the same reason it is not safe to tell the linker to start at `main` (`gcc -nostdlib -e main`): it may seem to work, and then crash the day the compiler uses a wide register. Nor can such a program end with `_exit` or `syscall()`, which live in the C library you just left out.

### Bare metal

With no kernel there is not even a stack. Make one before you do anything else.

```c4
define start() {
    asm (arm)     { ldr sp, =_stack_top;  b run; }
    asm (aarch64) { ldr x0, =_stack_top;  mov sp, x0;  b run; }
    asm (riscv64) { la  sp, _stack_top;   j run; }
}
```

`_stack_top` is a name your linker script gives. Here `run` must never return, and before it reads a global it must copy `.data` into memory and clear `.bss`.

`start` belongs to programs that bring their own startup. Link with C's runtime and the entry point is C's. Some systems, OpenBSD among them, refuse system calls that do not come from their own C library, so the examples above that call the kernel are for Linux.

**From 1979:** this is `crt0.s`, with the assembler moved inside the language.

## §22.8 — Whose _start

There can be only one `_start`. In a program made wholly of C4 it is C4's. In a program linked with C's runtime it is C's, and C4 steps aside: the compiler writes an ordinary C `main` that builds `args` and `env` and calls yours. Chapter 24 gives the rules.

**Where these come from.**

| Here | The precedent |
|---|---|
| nothing runs before `main` | Ada's `Preelaborate`, which limits what start-up code a unit may have |
| arguments and environment handed to `main` | Unix's third argument, `envp`, now with lengths |
| the auxiliary vector kept | a parallel: `getauxval` in C libraries on Linux |

<!-- web-nav-bot -->
---

[← Chapter 21 — What C's Runtime and Library Do Today](17-c-today.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 23 — c4rt: What the Compiler Calls →](19-c4rt.html)
<!-- /web-nav-bot -->
