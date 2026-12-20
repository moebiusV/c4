<!-- web-nav-top -->
[← Chapter 19 — Modules, Concurrency, and Whole-Program Debuggability](16-modules-concurrency-debug.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 21 — Startup: crt0 →](18-startup.html)

---
<!-- /web-nav-top -->

# Chapter 20 — What C's Runtime and Library Do Today

*Before fixing a thing, look at it.*

A C program of one line is never one line. Three other things come with it, usually spoken of as one:

- the **crt** (C runtime): small object files with names like `crt1.o` that the linker adds without being asked;
- the **compiler's helper library** (`libgcc` or `compiler-rt`): routines for things the processor cannot do in one instruction;
- the **libc** (C library): `printf`, `malloc`, `fopen` and the rest.

## §20.1 — Before and After main

The **kernel** is the part of the operating system that is always running and owns the hardware. When you start a program, the kernel puts your arguments, your **environment** (a list of `name=value` settings) and a table of facts about the machine on the stack, and jumps to a label called `_start`. Not to `main`. The crt's code at `_start` then moves addresses to wherever the program was loaded, sets up each thread's private variables, plants a **canary** (a random value that exposes a buffer overrun), runs any **constructors** (functions a library wants run first), and only then calls `main`. When `main` returns, `exit` runs the functions registered with `atexit` and **flushes** `stdio`'s buffers, which means writes out the text it had been saving up.

**From 1979:** your `crt0.s` pushed `argc` and `argv`, called `main` and called `exit`. You could read it over one cup of coffee.

The cost shows when it bites. Saved-up output vanishes if the program is killed. It is printed twice if the program makes a copy of itself (`fork`) while the buffer is full.

## §20.2 — The Calls Nobody Wrote

```c
unsigned long long ratio(unsigned long long a, unsigned long long b)
{
    return a / b;
}
```

On a 32-bit processor there is no instruction for this, so the compiler emits a call to `__udivdi3`. Copying a large structure emits a call to `memcpy`, even in a program that claims to use no library. You met the same thing on a PDP-11 without the multiply hardware. The difference is scale, and that nothing in your source gives a sign of it.

## §20.3 — A String Is a Promise Nobody Checks

The library's troubles begin with its idea of a string. A C string ends at the first zero byte. The function filling it cannot tell how much room there is unless someone tells it, and tells it correctly.

```c
#include <string.h>
#include <stdio.h>
void greet(const char *name)
{
    char buf[16];
    strcpy(buf, "Hello, ");
    strcat(buf, name);       /* a long name runs off the end */
    puts(buf);
}
```

The standard repairs have traps of their own. `strncpy` may leave the result with **no** terminating zero. `strncat`'s size argument is the room *left*, not the size of the buffer, and is very often passed wrongly. `snprintf` is safe and returns the length it *wanted*, which callers add to a pointer without looking.

```c4
define greet(name []u8) {
    var buf [..16]u8 := "";
    buf.append("Hello, ");
    buf.append(name);        // does not fit: a stated failure
}
```

A buffer that carries its capacity, and a name that carries its length, leave nothing to pass wrongly.

## §20.4 — Growing a Buffer

Making the buffer larger when the text does not fit brings its own troubles.

```c
#include <stdlib.h>
int grow(char **p, size_t count, size_t size)
{
    *p = realloc(*p, count * size);     /* two bugs */
    return *p != NULL;
}
```

First, if `count * size` is larger than a `size_t` can hold it wraps to a small number, `realloc` succeeds, and the caller writes far beyond it. Second, if `realloc` fails it returns `NULL` and leaves the old block alone, but that line has just overwritten the only pointer to it.

```c4
define add(line []u8, log @[..]u8 in heap) bool {
    match (log.append(line)) {
        Ok        => true,
        Failed(e) => false,      // log is unchanged
    }
}
```

The growable array does its own arithmetic and reports when it cannot grow. The mistake C invites is not available.

## §20.5 — The Library's Habits

| Habit | What happens |
|---|---|
| Errors reported in a global, `errno` | a failure you ignore looks exactly like success |
| Strings end at a zero byte | every length is a search; every copy can run over |
| `atoi` | cannot report failure at all |
| `printf` format strings | a small second language, run while your program runs |
| Hidden saved state (`strtok`) | two users at once corrupt each other |
| **Locale** (national settings) | the same input reads differently on another machine |
| Saving a file with `rename` | can come back empty after a power cut |

Most of these were harmless on a machine with one processor, one user at a terminal and no network. None of them is harmless now.

## §20.6 — Why You Cannot Simply Leave It Out

C can be compiled **freestanding**, meaning without the usual library, as kernels are. It is a half-supported dialect: a few routines are still silently required, and there is no list of what a given line will call. The Ada language has for decades let a program state what it will not use, and have the compiler hold it to that. C4 takes that idea and early C's habit of keeping the language small.

<!-- web-nav-bot -->
---

[← Chapter 19 — Modules, Concurrency, and Whole-Program Debuggability](16-modules-concurrency-debug.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 21 — Startup: crt0 →](18-startup.html)
<!-- /web-nav-bot -->
