<!-- web-nav-top -->
[← Chapter 7 — c4rt: What the Compiler Calls](07-c4rt.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 9 — libc4: Errors and Buffers →](09-errors-buffers.html)

---
<!-- /web-nav-top -->

# Chapter 8 — Runtime Profiles: From Nothing to Living With C

*The rule: the runtime is your choice, and the choice is written in the binary.*

A **runtime profile** is a statement of which supporting code a program may use.

## §8.1 — Four Profiles

| Profile | Startup | c4rt | libc4 | C's runtime and library |
|---|---|---|---|---|
| `rt(none)` | none | no | no | no |
| `rt(c4rt)` | none | yes | no | no |
| `rt(c4)` | C4's | yes | yes | no |
| `rt(c)` | C's | yes | yes | yes |

The profile is recorded inside the compiled file. (The four spellings, and which one an everyday program gets, are still to be decided.)

## §8.2 — No Runtime at All

**From 1979:** you have written this. A boot block, a device's first instructions, a standalone diagnostic: your code and nothing else. Keeping it that way with a modern C compiler is a struggle, because the compiler adds calls behind your back and you find out at link time, or on the board.

Under `rt(none)` a construct that would need a routine gets one of three treatments: it is compiled in place; or you supply the routine under a documented name; or compiling stops and says why.

```text
error: u64 division needs c4rt.udiv64 and this program is rt(none)
  --> boot.c4:12   let q := ticks / hz;
  help: use a u32 divisor, shift if hz is a power of two,
        or define udiv64
```

The test is blunt: the finished program's symbol table holds your symbols and nothing else. Library routines that need no support, such as whole-number math, may still be used; they are compiled in like your own.

## §8.3 — C4 Without C's Library

`rt(c4)` uses C4's startup and talks to the kernel directly, by **system calls** (a program's requests to the kernel). Linux promises that those requests keep their meaning from one release to the next, so this works there, and on bare hardware where you write the lowest layer yourself. OpenBSD, macOS, illumos and Windows require programs to go through the system's own library, so on them the everyday profile is `rt(c)`.

## §8.4 — Living With C

Most C4 code will share a program with C. These rules keep that dull, which is the aim:

- **Own names.** libc4 defines no `malloc`, `printf`, `errno` or `environ`.
- **One `_start`.** C's startup keeps it.
- **No interception.** libc4 gets memory from C's allocator and calls the kernel through C's functions, so the usual checking and tracing tools see everything.
- **No hidden shared state.** libc4 has no `errno`, no locale and no buffers of its own behind your back. If you write to the same file through C's `stdout`, flushing it is your job.
- **C gets its due.** C libraries' constructors and exit functions run as they expect.

```c
/* C calling C4: nothing special */
#include "stats.h"        /* generated */
printf("%f\n", mean(xs));
```

## §8.5 — Mixing Profiles

A library built `rt(none)` fits into any program. One built `rt(c4)` cannot join a program that uses C's runtime, nor the reverse. The linker says so and names both, instead of building a program with two ideas of how to begin.

<!-- web-nav-bot -->
---

[← Chapter 7 — c4rt: What the Compiler Calls](07-c4rt.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 9 — libc4: Errors and Buffers →](09-errors-buffers.html)
<!-- /web-nav-bot -->
