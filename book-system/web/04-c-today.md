<!-- web-nav-top -->
[← Chapter 3 — Debugging](03-debugging.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 5 — Startup: crt0 →](05-startup.html)

---
<!-- /web-nav-top -->

# Chapter 4 — What C's Runtime and Library Do Today

*Before fixing a thing, look at it.*

A C program of one line is never one line. Between the kernel and your `main` sits the **crt** (C runtime): small object files with names like `crt1.o` that the linker adds without being asked. Beneath your expressions sits the compiler's helper library, **libgcc** or **compiler-rt**. Beside your calls sits **libc**. The three are usually spoken of as one, and they are not.

## §4.1 — Before and After main

The kernel enters a program at `_start` with the arguments, the environment and the **auxiliary vector** (a list of facts such as page size and processor features) on the stack. C's startup code relocates the program if it is position independent, sets up thread-local storage, seeds the stack protector, runs constructor functions from `.init_array`, and calls `main`. When `main` returns, `exit` runs the `atexit` handlers and flushes every stdio stream.

The cost is mostly invisible until it bites. A constructor in some linked library runs before your first line. Output buffered by stdio and never flushed vanishes when the process dies by a signal, and is printed twice when a process forks with a full buffer. The auxiliary vector is read and thrown away.

## §4.2 — The Calls Nobody Wrote

```c
uint64_t ratio(uint64_t a, uint64_t b) { return a / b; }
```

On a 32-bit processor there is no instruction for this, so the compiler emits a call to `__udivdi3`. Copying a large struct emits a call to `memcpy`, even in a program that claims to use no library: GCC documents that freestanding code must still provide `memcpy`, `memmove`, `memset` and `memcmp`. These are reasonable routines. The trouble is that the source gives no sign of them.

## §4.3 — The Library's Habits

| Habit | Result |
|---|---|
| Errors in the global `errno` | an ignored failure looks exactly like success |
| NUL-terminated strings | every length is a search, every copy a chance to overrun |
| `atoi` | cannot report failure, and overflow is undefined |
| `printf` format strings | a second language interpreted at run time |
| Hidden static buffers (`strtok`) | not safe to call twice at once |
| Locale | the same input parses differently on another machine |
| `rename` without `fsync` | an "atomic" save can come back empty after a power cut |

## §4.4 — Why It Cannot Be Left Out

A C program can be built freestanding, but it is a separate dialect with most of the library gone and a few routines still silently required. There is no list of what a given construct will call, and no option that says *tell me, or refuse*. Ada has had that for decades: `pragma Restrictions` states what a program may not use, and runtimes from full to none are ordinary configurations. C4 takes that idea and C's habit of keeping the language small.

<!-- web-nav-bot -->
---

[← Chapter 3 — Debugging](03-debugging.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 5 — Startup: crt0 →](05-startup.html)
<!-- /web-nav-bot -->
