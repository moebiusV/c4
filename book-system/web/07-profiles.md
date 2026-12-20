<!-- web-nav-top -->
[← Chapter 6 — c4rt: What the Compiler Calls](06-c4rt.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 8 — libc4: Errors and Buffers →](08-errors-buffers.html)

---
<!-- /web-nav-top -->

# Chapter 7 — Runtime Profiles: From Nothing to Living With C

*The rule: the runtime is a choice, and the choice is written in the binary.*

## §7.1 — Four Profiles

| Profile | Startup | c4rt | libc4 | C's runtime and library |
|---|---|---|---|---|
| `rt(none)` | none | no | no | no |
| `rt(c4rt)` | none | yes | no | no |
| `rt(c4)` | C4's | yes | yes | no |
| `rt(c)` | C's | yes | yes | yes |

The profile is recorded in the artifact's interface section. (The four spellings, and which profile a hosted program gets by default, are still open.)

## §7.2 — No Runtime at All

`rt(none)` is modeled on Ada's zero-footprint runtimes. A construct that would need a routine gets one of three treatments:

1. it is compiled in place;
2. the program supplies the routine under a documented name;
3. compilation fails, naming the construct and the routine it wanted.

```text
error: u64 division needs c4rt.udiv64 and this artifact is rt(none)
  --> boot.c4:12   let q := ticks / hz;
  help: use a u32 divisor, shift if hz is a power of two, or define udiv64
```

The third treatment is the point. C's freestanding mode finds out at link time, or on the board. The test for the profile is blunt: the symbol table of the finished program holds the program's own symbols and nothing else.

Code from libc4 that needs no runtime, such as integer math, may still be used. It is compiled into the program like your own.

## §7.3 — C4 Without a C Library

`rt(c4)` uses C4's startup and makes system calls directly. It works on Linux, whose system-call interface is stable, and on bare machines where you supply the layer that talks to the hardware. OpenBSD, macOS, illumos and Windows require programs to go through their own system libraries, so there the hosted profile is `rt(c)`.

## §7.4 — Living With C

Most C4 code will share a program with C. The rules that make this dull:

- **Own names.** libc4 exports no `malloc`, `printf`, `errno` or `environ`.
- **One `_start`.** C's startup owns it; C4's `main` is reached through an ordinary C `main`.
- **No interposing.** libc4 gets memory from C's allocator and enters the kernel through C's wrappers, so `LD_PRELOAD`, sanitizers and replacement allocators see everything.
- **No hidden shared state.** libc4 has no `errno`, no locale and no stream buffers of its own that C could trip over. A descriptor shared with C's `stdout` is yours to flush.
- **C gets its due.** Constructors, thread-local storage and `atexit` handlers of C libraries run as they expect.

```c
/* C calling into C4: nothing special */
#include "stats.h"        /* generated */
printf("%f\n", mean(xs));
```

## §7.5 — Mixing Profiles

A library built `rt(none)` can go into any program. A library built `rt(c4)` cannot go into a program that links C, and a library built `rt(c)` cannot go into one that does not. The linker says so, naming both artifacts, instead of producing a program with two ideas of how to start.

<!-- web-nav-bot -->
---

[← Chapter 6 — c4rt: What the Compiler Calls](06-c4rt.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 8 — libc4: Errors and Buffers →](08-errors-buffers.html)
<!-- /web-nav-bot -->
