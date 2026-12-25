<!-- web-nav-top -->
[← Chapter 14 — Modules, Concurrency, and Whole-Program Debuggability](12-modules-concurrency-debug.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Quick Reference Card: C4 for C Programmers →](14-quick-reference.html)

---
<!-- /web-nav-top -->

# Afterword: From Chronicle to Compiler

Every language design starts on paper; the ones that matter survive contact with a real parser, a real corpus, and a real backend. C4 is built along three converging engineering tracks designed to keep the language honest from day one.

## Bug Classes Abolished by Construction

| Disaster Class | Why It Happens in C / POSIX | What Makes It Unwriteable in C4 |
|---|---|---|
| Buffer over-read (Heartbleed-style) | Pointer decay + NUL-terminated `char *` | `[N]T` / slices carry exact length; `len` vs. `cnt` |
| Switch fall-through / `goto fail` | Implicit fall-through + silent `if` assign | Stops by default (`continue` opts in); `=` vs. `:=` |
| Unit mismatch (Mars Climate Orbiter) | Weak `typedef double` erases dimensions | Erased compile-time rational units (zero runtime cost) |
| Wrong byte order (Port 20480) | Manual `htons` / `ntohs` easy to forget | `be`, `le`, `pdp`, `bytes(...)` live in the type |
| Strict-aliasing miscompilation | Untracked pointer casts & union UB | `tunion layout` + linear lexical `as` views |
| Deleted overflow bounds checks | Signed overflow UB empowers optimizer | `wrap` by default; enforced `nowrap`, `sat`, `trap` |
| Iterator / realloc invalidation | Unchecked pointers into growing buffers | Capacity-derived `pinned` vs. `movable` mobility |
| Catastrophic regex backtracking (ReDoS) | Backreferences in runtime regex engines | Compile-time `regex { }`, linear-time engine only |
| SQL injection | String-concatenated query parameters | `sql { }` binds C4 names as parameters only |
| Header / binary ABI skew | Separate `.h` headers drift from `.o`/`.a` | Content-addressed `.c4.iface` two-hash ABI in object |
| `errno` / `volatile` data races | Global error state + misused `volatile` | `tunion` results; Axis 5 `atomic`/`shared`/`mmio` |
| Forgotten `flush` / truncated save | Silent exit + non-atomic file writes | Linear `Writer`, `Fd`, temp-file `commit`/`discard` |

## Track 1: Executable HyperBNF Grammars (Core C4 to Full C4)

Core C4 already has an executable HyperBNF grammar evolved from `c99.hbnf`. It passes `hbnf --lint` with zero diagnostics, generates parsers cleanly across C, Rust, Zig, and Ada, compiles cleanly under `gcc -Wall -Wextra`, `rustc`, and `gnatmake`, parses positive test suites covering the full precedence ladder, Unicode operator aliases, and `tunion ... layout` overlays, and rejects forbidden C traps (`==`, `!=`, `&&`, `||`, `?:`, and V6 `x =- 4`).

Inside HyperBNF itself, Core C4 serves as the default jet language and Tier-2 lowering AST (Abstract Syntax Tree, the compiler's structured tree representation of parsed code), so one clean grammar description compiles parsers and semantic helpers across C, Rust, Zig, Ada, and future targets.

## Track 2: Edgewise PCC Migration over Research Unix V7

Because C4 follows standard C (modern PCC dialect) wherever the specification is silent, we can test every edition on real operating-system code: evolving Ragge's PCC (augmented with Dennis Ritchie's PDP-11 and Steve Johnson's VAX optimizations) edgewise over Research Unix V7 / koitix. Pure syntactic editions verify by producing **byte-identical assembly** against the previous edition; token reassignments obey the **two-edition rule**; and an optional Ada emitter provides differential testing to flush out any under-specified corner in C4's zero-UB guarantee.

## Track 3: Direct LLVM Native Backend

The full C4 grammar and semantic front end (name resolution, five-axis type checking, refinement elision, exhaustiveness proofs, guaranteed DCE, and `.c4.iface` emission) hand a typed AST directly to LLVM (LLVM IR intermediate representation, ORC JIT just-in-time compiler, and `lld`, the LLVM linker) for native compilation across x86-64, AArch64, RISC-V, and PDP-64 without requiring C as an intermediary.

The twelve footguns of C have clear, tested answers; the precedence ladder stands intact; inline assembly connects straight to the hardware; and the portable assembler is back in the programmer's hands.

## Volume 2: Using C4 on a POSIX System

A language is not yet a system. What happens before `main`? Which routines does the compiler call that you never wrote? How is a file saved so that a power cut cannot empty it? Volume 2, *Using C4 on a POSIX System*, takes up where the compiler stops.

<!-- web-nav-bot -->
---

[← Chapter 14 — Modules, Concurrency, and Whole-Program Debuggability](12-modules-concurrency-debug.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Quick Reference Card: C4 for C Programmers →](14-quick-reference.html)
<!-- /web-nav-bot -->
