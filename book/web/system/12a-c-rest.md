<!-- web-nav-top -->
[← Chapter 14 — Constant Databases, Trees and Random Numbers](12-cdb-trees-random.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 16 — The Math Library →](13-math.html)

---
<!-- /web-nav-top -->

# Chapter 15 — The Rest of C's Library

*The rule: what the language can do, the library need not.*

## §15.1 — Headers That Became the Language

Several of C's headers exist to patch over something the language lacks. When the language has it, the header has nothing left to do.

| C | C4 | What the types change |
|---|---|---|
| `stdbool.h` | `bool` | built in |
| `stdint.h`, `inttypes.h` | `u8` to `u64`, `usize` | no format macros: the compiler knows each argument's type |
| `limits.h`, `float.h` | questions asked of the type | `where` states a range and is checked |
| `stddef.h`, `NULL`, `offsetof` | optional values; layout questions | no null that is also a pointer |
| `stdalign.h`, `stdnoreturn.h` | `align(N)`, `never` | part of the type |
| `errno.h` | `tunion` results | see Chapter 2 |

## §15.2 — Checks, Jumps and Variable Arguments

Three small facilities get round things C's functions cannot say. `assert` states a condition the types cannot. `setjmp` and `longjmp` return through many callers at once. `stdarg.h` lets one function take arguments of any number and kind, which it must then guess.

C4 can say all three directly: a condition in a type, a result that callers pass up, and a slice or tuple whose types are known.

| C | C4 | What the types change |
|---|---|---|
| `assert`, `static_assert` | `where`, and checks made while compiling | a failure names the condition and the value |
| `setjmp`, `longjmp` | `tunion` results passed up | no jump past cleanup; no variable left in doubt |
| `va_list`, `va_start`, `va_arg` | slices and tuples | every argument keeps its type |
| `assert(0)`, `__builtin_unreachable` | `never` | the compiler knows control stops |
| `tgmath.h`, `_Generic` | generics with `where` | one name, chosen by type |

`longjmp` leaps out of the middle of a call chain, past every `free` and `close` on the way. Returning a result takes a line more in each caller, and nothing is left behind.

## §15.3 — Moving Over

```c
if (setjmp(env)) { cleanup(); return -1; }
parse(s);                  /* calls longjmp(env, 1) on error */
```

```c4
match (parse(s)) {
    Ok(tree) => use_tree(tree),
    Bad(at)  => report_at(at),
}
```

**Watch for:**

- Every function between the old `longjmp` and its `setjmp` now returns a result. The compiler finds them for you, one at a time.
- `assert` that vanished in release builds may have hidden a side effect. `where` conditions have none.

**Where these come from.**

| Here | The precedent |
|---|---|
| `tunion` results in place of `longjmp` | ML and Rust |
| `never`, the type of what does not return | Rust writes it `!`, and TypeScript `never` |

<!-- web-nav-bot -->
---

[← Chapter 14 — Constant Databases, Trees and Random Numbers](12-cdb-trees-random.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 16 — The Math Library →](13-math.html)
<!-- /web-nav-bot -->
