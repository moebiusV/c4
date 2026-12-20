<!-- web-nav-top -->
[← Chapter 1 — The ABI: The Interface Travels With the Binary](01-abi.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 3 — Debugging →](03-debugging.html)

---
<!-- /web-nav-top -->

# Chapter 2 — Inspecting a Binary

*The problem: a C object file says almost nothing about itself.*

`nm` lists names. `objdump` shows instructions. Neither can tell you the type of a parameter, how much padding a struct carries, or which library routine a line of source dragged in. C programmers reconstruct these facts from headers, compiler documentation and guesswork. C4 writes them down when it compiles, and reads them back on request.

## §2.1 — Asking About One Function

```text
$ c4 explain fn mean
symbol:   mean   (C ABI)
params:   xs     ([]f64)  -> pointer, length
return:   f64
calls:    c4.math.sum      (sugar: fold over xs)
          c4rt.trap        (refinement check: len xs <> 0)
removed:  2 branches under const DEBUG is false
```

The last three lines are what C cannot give you. `calls` lists every routine the function reaches into the library or the runtime for, *including the ones no call expression mentions*, and says which construct caused each. A `for ... fold` that became a single loop says so; one that could not says why.

## §2.2 — What Got Linked, and Why

The same data answers the question that decides program size:

```text
$ c4 explain link server
c4.io.write_all      <- server.reply
c4.fmt.u64           <- server.reply    (fmt of u64)
c4.rt.heap           <- session.table   (type names "in heap")
not linked: c4.fmt.f64, c4.math, c4.quaternion, reflection tree
```

If a routine is in your program, some line of yours asked for it, and this shows which. That is the test of the rule that you pay only for what you use.

## §2.3 — Comparing Two Releases

`c4 abi-diff old new` reads the interface sections of two libraries and separates two kinds of change that a C programmer usually learns about from a crash report. A **source** change means clients must be edited. A **binary** change means clients must be recompiled. A change of runtime profile is reported as its own kind, because it alters what a client must link.

## §2.4 — Headers for C

C callers get a header generated from the artifact, never written by hand:

```c
/* generated from libstats.a: do not edit */
typedef struct c4_slice_f64 {
    const double *ptr;
    size_t len;
} c4_slice_f64;
double mean(c4_slice_f64 xs);
_Static_assert(sizeof(c4_slice_f64) == 16, "ABI size");
```

The `_Static_assert` (a compile-time check that stops the build) means a header from one version cannot quietly be used against a different layout on the same compiler target.

<!-- web-nav-bot -->
---

[← Chapter 1 — The ABI: The Interface Travels With the Binary](01-abi.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 3 — Debugging →](03-debugging.html)
<!-- /web-nav-bot -->
