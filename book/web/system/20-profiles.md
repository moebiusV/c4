<!-- web-nav-top -->
[← Chapter 23 — c4rt: What the Compiler Calls](19-c4rt.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 25 — Inspecting a Binary →](21-inspecting.html)

---
<!-- /web-nav-top -->

# Chapter 24 — Runtime Profiles: From Nothing to Living With C

*The rule: the runtime is your choice, and the choice is written in the binary.*

A **runtime profile** is a statement of which supporting code a program may use.

## §24.1 — Four Profiles

| Profile | Startup | c4rt | libc4 | C's runtime and library |
|---|---|---|---|---|
| `rt(none)` | none | no | no | no |
| `rt(c4rt)` | none | yes | no | no |
| `rt(c4)` | C4's | yes | yes | no |
| `rt(c)` | C's | yes | yes | yes |

The profile is recorded inside the compiled file.

## §24.2 — No Runtime at All

**From 1979:** you have written this. A boot block, a device's first instructions, a standalone diagnostic: your code and nothing else. Keeping it that way with a modern C compiler is a struggle, because the compiler adds calls behind your back and you find out at link time, or on the board.

Under `rt(none)` a construct that would need a routine gets one of three treatments: it is compiled in place; or you supply the routine under a documented name; or compiling stops and says why.

```text
error: u64 division needs c4rt.udiv64 and this program is rt(none)
  --> boot.c4:12   let q := ticks / hz;
  help: use a u32 divisor, shift if hz is a power of two,
        or define udiv64
```

The test is blunt: the finished program's symbol table holds your symbols and nothing else. Library routines that need no support, such as whole-number math, may still be used; they are compiled in like your own.

## §24.3 — A Device With No Room

A small example shows what the profile buys. A small controller may have 16 kilobytes for its program. Here is a routine for one, turning a number into the digits for its display, written so that nothing else is needed:

```c
#include <stdint.h>
size_t put_dec(char *out, uint32_t v)
{
    char tmp[10];
    size_t n = 0, i = 0;
    do { tmp[n++] = '0' + v % 10; v /= 10; } while (v);
    while (n) out[i++] = tmp[--n];
    return i;
}
```

```c4
define put_dec(out @[10]u8, v u32) usize {
    var tmp [10]u8 := 0;
    var n usize := 0;
    var i usize := 0;
    var rest u32 := v;
    loop {
        tmp[n] := ('0' + rest % 10) as u8;
        rest /= 10;
        n += 1;
        if (rest = 0) { break; }
    }
    while (n > 0) { n -= 1; out[i] := tmp[n]; i += 1; }
    return i;
}
```

They look alike, and should. The difference is in the promise. The C version may, with a different compiler or option, grow a call to a helper for the division. The C4 version built `rt(none)` either divides with instructions or refuses to build.

## §24.4 — C4 Without C's Library

`rt(c4)` uses C4's startup and talks to the kernel directly, by **system calls** (a program's requests to the kernel). Linux promises that those requests keep their meaning from one release to the next, so this works there, and on bare hardware where you write the lowest layer yourself. OpenBSD, macOS, illumos and Windows require programs to go through the system's own library, so on them the everyday profile is `rt(c)`.

## §24.5 — Living With C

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

## §24.6 — Calling C From C4

The traffic also runs the other way. Living with C goes both ways. C4 calls a C function by declaring it:

```c4
pub extern "c" define crc32(crc u64, buf *u8, len u32) u64;

define checksum(data []u8) u64 {
    return crc32(0, data.ptr, data.len as u32);
}
```

```c
/* the C side, from the zlib library */
unsigned long crc32(unsigned long crc,
                    const unsigned char *buf, unsigned len);
```

The declaration is the one place where the programmer's word is taken on trust, because a C library records nothing to check it against. Note also what had to be done: the slice was taken apart into pointer and length, which is all C can receive, and the length was narrowed, which C4 makes visible.

## §24.7 — Mixing Profiles

A library built `rt(none)` fits into any program. One built `rt(c4)` cannot join a program that uses C's runtime, nor the reverse. The linker says so and names both, instead of building a program with two ideas of how to begin.

**Where these come from.**

| Here | The precedent |
|---|---|
| `rt(none)`, and supplying a routine yourself | GNAT's `No_Run_Time` and zero-footprint runtimes, and Ada's `pragma Restrictions` |
| a choice of how much runtime to have | the freestanding C of kernels, here given a full definition |

<!-- web-nav-bot -->
---

[← Chapter 23 — c4rt: What the Compiler Calls](19-c4rt.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 25 — Inspecting a Binary →](21-inspecting.html)
<!-- /web-nav-bot -->
