<!-- web-nav-top -->
[← Chapter 4 — What C's Runtime and Library Do Today](04-c-today.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 6 — c4rt: What the Compiler Calls →](06-c4rt.html)

---
<!-- /web-nav-top -->

# Chapter 5 — Startup: crt0

*The rule: nothing runs that you cannot see.*

## §5.1 — The Shape of a Program

```c
/* Standard C */
int main(int argc, char **argv, char **envp);
```
```c4
// C4
pub define main(args [][]u8, env [][]u8) Status {
    return 0;
}
```

Arguments arrive as **counted byte strings**: each one is a pointer and a length, so nothing has to search for a terminating zero. They are bytes, not text, because the kernel does not promise valid UTF-8. Treating an argument as text is a checked step, and it can fail like any other.

`Status` is a `u8` with a refinement. The system keeps only eight bits of an exit status, so C's `return 256;` reports success. In C4 it does not compile. `exit` has the type `never`, so the compiler knows nothing follows it.

## §5.2 — Nothing Before, Nothing After

C4 code has no constructors: file-scope values are constants or filled in by the linker. No C4 function runs before `main`. Constructors inside linked C libraries still run, since those libraries depend on them.

No C4 function runs after `main` either. There is no `atexit` list and no automatic flush. A buffered writer is a value the program owns, and the compiler rejects a path on which it is neither flushed nor discarded (Chapter 8). This removes two C surprises at once: the lost buffer and the doubled buffer.

## §5.3 — What Startup Keeps

The facts C throws away are typed values:

```c4
let page usize := runtime.auxv.page_size;
let seed [16]u8 := runtime.auxv.random;
```

The record holds the page size, processor capability bits, sixteen random bytes the kernel supplies to every new process, and the address of the **vDSO** (a small library the kernel maps into each process so that reading the clock need not enter the kernel).

## §5.4 — Only the Parts That Are Needed

| Step | Present when |
|---|---|
| Self-relocation | the program is a static position-independent executable |
| Thread-local storage | the program has thread-local data |
| Stack-protector canary | stack protection is on |
| Argument slicing | `main` takes `args` or `env` |
| C's constructors | a linked C library has them |

A program whose `main` takes nothing, uses no threads and returns a constant needs a handful of instructions before `main` and one system call after it.

## §5.5 — Whose _start

The kernel's entry point has one owner. In a C4-only program it is C4's crt0. In a program linked with C's runtime it is C's, and crt0 steps aside: the compiler emits an ordinary C `main` that builds `args` and `env` and calls yours. Chapter 7 gives the rules.

<!-- web-nav-bot -->
---

[← Chapter 4 — What C's Runtime and Library Do Today](04-c-today.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 6 — c4rt: What the Compiler Calls →](06-c4rt.html)
<!-- /web-nav-bot -->
