<!-- web-nav-top -->
[← Chapter 2 — Modules, Concurrency, and Whole-Program Debuggability](02-modules-concurrency-debug.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 4 — Debugging →](04-debugging.html)

---
<!-- /web-nav-top -->

# Chapter 3 — Inspecting a Binary

*The problem: a compiled C program says almost nothing about itself.*

A **binary** is the file the compiler and linker produce: machine instructions, the initial values of data, and a few tables. Ask one what it is and C gives you little. `nm` lists the **symbols** (the names of functions and variables that the linker matches up). `size` tells you how many bytes of code and data there are. `objdump` turns the instructions back into assembly language. None of them can say what type a parameter had, or why a 3-line program came out at 700 kilobytes.

**From 1979:** you had `nm`, `size` and `adb`, and they were nearly enough, because you could hold the whole program in your head. Programs are now thousands of times larger and pull in libraries written by people you will never meet.

C4 writes these facts down when it compiles and reads them back when asked.

## §3.1 — Asking About One Function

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

## §3.2 — What Got Linked, and Why

**Linking** is the step that joins your object files with the library routines they use. The same stored facts answer the question that decides how big a program is:

```text
$ c4 explain link server
c4.io.write_all   <- server.reply
c4.fmt.u64        <- server.reply      (prints a u64)
c4.rt.heap        <- session.table     (a type says "in heap")
not linked: floating-point printing, math, quaternions, reflection
```

If a routine is in your program, some line of yours asked for it, and this shows which.

## §3.3 — Comparing Two Releases

You ship a library, and a month later you ship it again. Will programs built against the first still work with the second? `c4 abi-diff old new` answers by reading both files. A **source** change means those programs must be edited. A **binary** change means they need only be compiled again. C programmers usually learn which it was from a crash.

## §3.4 — Headers for C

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

<!-- web-nav-bot -->
---

[← Chapter 2 — Modules, Concurrency, and Whole-Program Debuggability](02-modules-concurrency-debug.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 4 — Debugging →](04-debugging.html)
<!-- /web-nav-bot -->
