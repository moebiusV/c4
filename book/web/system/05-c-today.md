<!-- web-nav-top -->
[← Chapter 4 — Debugging](04-debugging.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 6 — Startup: crt0 →](06-startup.html)

---
<!-- /web-nav-top -->

# Chapter 5 — What C's Runtime and Library Do Today

*Before fixing a thing, look at it.*

A C program of one line is never one line. Three other things come with it, usually spoken of as one:

- the **crt** (C runtime): small object files with names like `crt1.o` that the linker adds without being asked;
- the **compiler's helper library** (`libgcc` or `compiler-rt`): routines for things the processor cannot do in one instruction;
- the **libc** (C library): `printf`, `malloc`, `fopen` and the rest.

## §5.1 — Before and After main

The **kernel** is the part of the operating system that is always running and owns the hardware. When you start a program, the kernel puts your arguments, your **environment** (a list of `name=value` settings) and a table of facts about the machine on the stack, and jumps to a label called `_start`. Not to `main`. The crt's code at `_start` then moves addresses to wherever the program was loaded, sets up each thread's private variables, plants a **canary** (a random value that exposes a buffer overrun), runs any **constructors** (functions a library wants run first), and only then calls `main`. When `main` returns, `exit` runs the functions registered with `atexit` and **flushes** `stdio`'s buffers, which means writes out the text it had been saving up.

**From 1979:** your `crt0.s` pushed `argc` and `argv`, called `main` and called `exit`. You could read it over one cup of coffee.

The cost shows when it bites. Saved-up output vanishes if the program is killed. It is printed twice if the program makes a copy of itself (`fork`) while the buffer is full.

## §5.2 — The Calls Nobody Wrote

```c
unsigned long long ratio(unsigned long long a, unsigned long long b)
{
    return a / b;
}
```

On a 32-bit processor there is no instruction for this, so the compiler emits a call to `__udivdi3`. Copying a large structure emits a call to `memcpy`, even in a program that claims to use no library. You met the same thing on a PDP-11 without the multiply hardware. The difference is scale, and that nothing in your source gives a sign of it.

## §5.3 — The Library's Habits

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

## §5.4 — Why You Cannot Simply Leave It Out

C can be compiled **freestanding**, meaning without the usual library, as kernels are. It is a half-supported dialect: a few routines are still silently required, and there is no list of what a given line will call. The Ada language has for decades let a program state what it will not use, and have the compiler hold it to that. C4 takes that idea and early C's habit of keeping the language small.

<!-- web-nav-bot -->
---

[← Chapter 4 — Debugging](04-debugging.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 6 — Startup: crt0 →](06-startup.html)
<!-- /web-nav-bot -->
