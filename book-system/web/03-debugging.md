<!-- web-nav-top -->
[← Chapter 2 — Inspecting a Binary](02-inspecting.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 4 — What C's Runtime and Library Do Today →](04-c-today.html)

---
<!-- /web-nav-top -->

# Chapter 3 — Debugging

*The problem: the program stops, and tells you almost nothing.*

C4's rule is **debuggable, not preventive**: the language lets you do the direct thing, and then makes sure you can find out what happened. That rule is kept mostly by tools you already have.

## §3.1 — Ordinary Tools Work

A C4 object is a C object with extra sections. `gdb`, `perf`, `addr2line`, `nm`, `strace` and `LD_PRELOAD` behave as they do with C. Where a function has a second, faster body for C4 callers, the DWARF records (the debugging information a compiler stores in a binary) name both bodies as the same function, so a breakpoint on `parse_packet` stops in whichever one ran.

## §3.2 — A Failed Check Says What Failed

C's `assert` prints a file and line. A null dereference prints nothing but `Segmentation fault`. C4 checks come from refinement types and views, and a failed one reports three things:

```text
trap: server.c4:41 in handle
  check:  self in 1..65535
  value:  0
  type:   Port
```

The handler that prints this is one replaceable routine in c4rt. A program with no handler linked stops on a single machine trap instruction, and a debugger recovers the same three facts from the DWARF records. Nothing about the report depends on the program having a runtime.

```c
/* Standard C: the bad value is gone by the time anything fails */
uint16_t port = parse(buf);      /* 0 slips through */
assert(port != 0);               /* "Assertion failed" */
```
```c4
// C4: the check is part of the type, and the report names the value
type Port is u16 be where self in 1..65535;
```

## §3.3 — The Codebase Knows Itself

The compiler saves its call graph, data-flow graph and effect sets (what each function can read, write, allocate or ask of the kernel) in an index on disk. The questions that cost an afternoon in C become queries:

- `callers(flush_log)`: everything that can reach it, however indirectly.
- `writers(config)`: every place a shared variable is changed.
- `effects(on_signal)`: whether a signal handler can end up allocating.

The editor, the debugger and the REPL read the same index. It is a build product. It is never linked into the program, so asking more questions never makes the program larger.

## §3.4 — Looking at Types While It Runs

`intrinsic.typeinfo(T)` answers at compile time and costs nothing. A program that wants to look a type up *by name* while running, to print an arbitrary record for instance, uses the reflection tree, a sorted table of types. The tree is linked only when the program performs such a lookup. A debugger never needs it, because DWARF already describes every type.

## §3.5 — When There Is No Runtime

A program built with no runtime (Chapter 7) is debugged the same way: trap instructions, DWARF, and the graph index. Only the printed report disappears, unless the program supplies its own handler, which is the arrangement Ada calls a last-chance handler.

<!-- web-nav-bot -->
---

[← Chapter 2 — Inspecting a Binary](02-inspecting.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 4 — What C's Runtime and Library Do Today →](04-c-today.html)
<!-- /web-nav-bot -->
