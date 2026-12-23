<!-- web-nav-top -->
[← Chapter 23 — Runtime Profiles: From Nothing to Living With C](20-profiles.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 25 — Debugging →](22-debugging.html)

---
<!-- /web-nav-top -->

# Chapter 24 — Inspecting a Binary

*The problem: a compiled C program says almost nothing about itself.*

A **binary** is the file the compiler and linker produce: machine instructions, the initial values of data, and a few tables. Ask one what it is and C gives you little. `nm` lists the **symbols** (the names of functions and variables that the linker matches up). `size` tells you how many bytes of code and data there are. `objdump` turns the instructions back into assembly language. None of them can say what type a parameter had, or why a 3-line program came out at 700 kilobytes.

**From 1979:** you had `nm`, `size` and `adb`, and they were nearly enough, because you could hold the whole program in your head. Programs are now thousands of times larger and pull in libraries written by people you will never meet.

C4 writes these facts down when it compiles and reads them back when asked.

## §24.1 — Why Is My Program So Big?

A student meets this on the first day. Six lines of C:

```c
#include <stdio.h>
int main(void)
{
    printf("hello\n");
    return 0;
}
```

Linked **statically** (with the library copied into the program, so that it runs on a machine that lacks the library), this is commonly several hundred kilobytes with the GNU C library. `printf` can print floating point, wide characters and locale-specific digit grouping, and it cannot know until it reads its format string which of these you will want. So all of it comes along.

```c4
pub define main() Status {
    out_put("hello\n");     // writes these bytes, nothing more
    return 0;
}
```

`out_put` takes a string. It has no format to read, so it needs no number printer. The general point is worth remembering in any language: a function that decides *while running* what to do forces the linker to include everything it might decide.

## §24.2 — Asking About One Function

To find out what a program holds, we start with a single function.

```c4
pub define mean(xs []f64) f64 {
    let total f64 := for x in xs fold s := 0.0 { s := s + x; };
    return total / xs.len as f64;
}
```
```text
$ c4 explain fn mean
symbol:   mean   (C ABI)
params:   xs     ([]f64)  -> pointer in rdi, length in rsi
return:   f64             -> xmm0
calls:    none
fused:    fold over xs became one loop
```

`rdi`, `rsi` and `xmm0` are **registers**, the processor's own few storage places, which on a modern 64-bit PC stand where `r0` to `r5` stood on your PDP-11. The last two lines are what C cannot give you. `calls` lists every library or runtime routine the function reaches for, *including ones that no call in your source mentions*, with the line that caused each.

To read the instructions themselves, ask for them in the program. `decompile(mean, string)` gives the function's assembly as text, and `decompile(mean, ast)` gives the same thing as a tree a program can walk. Add `as: llvm`, `as: gcc` or `as: pcc` to see a compiler's intermediate representation instead. Volume 1 introduces it with the special forms.

## §24.3 — What Got Linked, and Why

**Linking** is the step that joins your object files with the library routines they use. The same stored facts answer the question that decides how big a program is:

```text
$ c4 explain link server
c4.io.write_all   <- server.reply
c4.fmt.u64        <- server.reply      (prints a u64)
c4.rt.heap        <- session.table     (a type says "in heap")
not linked: floating-point printing, math, quaternions, reflection
```

If a routine is in your program, some line of yours asked for it, and this shows which.

## §24.4 — Reading the Facts Yourself

The same question can be asked of C, and it is worth seeing how far the answer goes. With C you reassemble the facts from several tools:

```text
$ nm -S --size-sort server | tail -2    # the largest symbols
$ objdump -d server | less              # the instructions
$ readelf -sW server | grep memcpy      # who asked for memcpy?
```

The last question has no good answer: `readelf` can say that `memcpy` is present, not why. With C4 the reason was recorded when the call was made:

```text
$ c4 explain link server memcpy
memcpy  <- session.copy_in   server.c4:88
           (assignment of a 4096-byte array)
```

That is a complete answer: the line, and the construct on it. You can now decide whether the copy was what you meant. Often it was not; an array was passed by value where a view of it would have done.

## §24.5 — Comparing Two Releases

You ship a library, and a month later you ship it again. Will programs built against the first still work with the second? `c4 abi-diff old new` answers by reading both files. A **source** change means those programs must be edited. A **binary** change means they need only be compiled again. C programmers usually learn which it was from a crash.

## §24.6 — Headers for C

A C program that calls your C4 code needs a **header**, a file of declarations. C4 generates it from the compiled library, so it cannot fall out of date:

```c
/* generated from libstats.a: do not edit */
typedef struct c4_slice_f64 {
    const double *ptr;
    size_t len;
} c4_slice_f64;
double mean(c4_slice_f64 xs);
_Static_assert(sizeof(c4_slice_f64) == 16, "ABI size");
```

A **slice** is a pointer together with a length, which is how C4 passes an array. `_Static_assert` is a check made while compiling: if the header and the compiler disagree about the size, the build stops.

**Where these come from.**

| Here | The precedent |
|---|---|
| asking the compiler why | parallels: SQL's `EXPLAIN` for queries, `go mod why` for dependencies |
| comparing two releases | a parallel: libabigail's `abidiff` |

<!-- web-nav-bot -->
---

[← Chapter 23 — Runtime Profiles: From Nothing to Living With C](20-profiles.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 25 — Debugging →](22-debugging.html)
<!-- /web-nav-bot -->
