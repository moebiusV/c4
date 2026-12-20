<!-- web-nav-top -->
[← Chapter 3 — Inspecting a Binary](03-inspecting.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 5 — What C's Runtime and Library Do Today →](05-c-today.html)

---
<!-- /web-nav-top -->

# Chapter 4 — Debugging

*The problem: the program stops, and tells you almost nothing.*

To **debug** is to find out why a program did what it did. C4's rule is **debuggable, not preventive**: the language lets you do the direct thing, and then makes sure you can find out what happened.

**From 1979:** you had `adb` and a core file (the image of memory written when a program died). Both still exist. What you did not have is a compiler that keeps its notes.

## §4.1 — Ordinary Tools Work

A C4 binary is an ordinary binary with extra sections, so the tools that exist today work on it: `gdb`, the usual debugger, which stops a program at a chosen line and lets you look around; `perf`, which measures where the time goes; `strace`, which prints every request the program makes of the kernel. Debuggers rely on **DWARF**, records the compiler stores beside the code saying which instruction came from which line and where each variable lives. Where C4 compiles a function twice, once for C callers and once for faster C4 callers, DWARF names both as one function, so a breakpoint on it stops in whichever ran.

## §4.2 — A Failed Check Says What Failed

A C program that follows a bad pointer prints `Segmentation fault` and nothing else. C4's checks come from its types, and a failed one reports the place, the rule and the value:

```c
/* Standard C: by the time anything fails, the bad value is gone */
uint16_t port = parse(buf);      /* 0 slips through */
assert(port != 0);               /* "Assertion failed" */
```
```c4
// C4: the rule is part of the type
type Port is u16 be where self in 1..65535;
```
```text
trap: server.c4:41 in handle
  check:  self in 1..65535
  value:  0
  type:   Port
```

A **trap** is a deliberate, immediate stop. The routine that prints this report belongs to c4rt and you may replace it. A program without one stops on a single trap instruction, and the debugger recovers the same three facts from DWARF.

## §4.3 — The Program's Own Map

The compiler also saves a **call graph** (which function calls which) and a record of who reads and writes each shared variable. Questions that cost an afternoon with `grep` become one command: who can reach `flush_log`, who changes `config`, can this signal handler end up allocating memory. The full list is in Chapter 2. The index lives on disk beside your build. It is never part of the program, so asking questions costs the program nothing.

## §4.4 — When There Is No Runtime

A program built with no runtime (Chapter 8) is debugged the same way: trap instructions, DWARF and the map. Only the printed report disappears, unless the program supplies its own handler. Ada calls that a **last-chance handler**, and it is a good name.

<!-- web-nav-bot -->
---

[← Chapter 3 — Inspecting a Binary](03-inspecting.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 5 — What C's Runtime and Library Do Today →](05-c-today.html)
<!-- /web-nav-bot -->
