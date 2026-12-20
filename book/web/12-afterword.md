<!-- web-nav-top -->
[← Chapter 11 — The Representation Floor: Cooperative Inline Assembly](11-inline-asm.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Quick Reference Card: C4 for C Programmers →](13-quick-reference.html)

---
<!-- /web-nav-top -->

# Afterword: From Chronicle to Compiler

Every language design starts on paper; the ones that matter survive contact with a real parser, a real corpus, and a real backend. C4 is built along three converging engineering tracks designed to keep the language honest from day one.

## Track 1: Executable HyperBNF Grammars (Core C4 to Full C4)

Core C4 already has an executable HyperBNF grammar evolved from `c99.hbnf`. It passes `hbnf --lint` with zero diagnostics, generates parsers cleanly across C, Rust, Zig, and Ada, compiles cleanly under `gcc -Wall -Wextra`, `rustc`, and `gnatmake`, parses positive test suites covering the full precedence ladder, Unicode operator aliases, and `tunion ... layout` overlays, and rejects forbidden C traps (`==`, `!=`, `&&`, `||`, `?:`, and V6 `x =- 4`).

Inside HyperBNF itself, Core C4 is slated to serve as the default jet language and Tier-2 lowering AST (Abstract Syntax Tree, the compiler's structured tree representation of parsed code), so one clean grammar description compiles parsers and semantic helpers across C, Rust, Zig, Ada, and future targets.

## Track 2: Edgewise PCC Migration over Research Unix V7

Because C4 follows standard C (modern PCC dialect) wherever the specification is silent, we can test every edition on real operating-system code: evolving Ragge's PCC (augmented with Dennis Ritchie's PDP-11 and Steve Johnson's VAX optimizations) edgewise over Research Unix V7 / koitix. Pure syntactic editions verify by producing **byte-identical assembly** against the previous edition; token reassignments obey the **two-edition rule**; and an optional Ada emitter provides differential testing to flush out any under-specified corner in C4's zero-UB guarantee.

## Track 3: Direct LLVM Native Backend

Once the full C4 grammar and semantic front end (name resolution, five-axis type checking, refinement elision, exhaustiveness proofs, guaranteed DCE, and `.c4.iface` emission) are complete, the typed AST wires directly into LLVM (LLVM IR intermediate representation, ORC JIT just-in-time compiler, and `lld`, the LLVM linker) for native compilation across x86-64, AArch64, RISC-V, and PDP-64 without requiring C as an intermediary.

## The Compact Decision Queue (Twelve Remaining Forks)

Everything foundational in C4 is settled. Only twelve narrow syntax and semantic choices remain open in §18 of the C4 specification for final sign-off as the full compiler comes online:

1. **Comptime primary spelling:** Keep `compile_if`/`compile_when`/`compile_match` with `□`/`◇` as Unicode aliases, or make `□`/`◇` the sole spelling (and reserve `◈` + `⟦ ⟧` if multi-stage nesting is added)?
2. **Shift associativity:** Keep `<<`/`>>` left-associative (default), or make right-associative like `^`?
3. **`view` keyword vs. implicit `as`:** Keep explicit `view` type adjective, or let `as` carry the view discipline implicitly (and unify `@T` with linear view borrows)?
4. **Implicit vs. explicit truthiness:** Permit `if (x)` via OR-reduce truth-collapse, or require explicit `if (x <> 0)`?
5. **Fexpr `env_record` mutability:** Immutable-at-capture (maximizing statically compiled operatives) vs. live-aliasing mutable slots?
6. **Un-prefixed juxtaposed initializers:** Keep `let x u32 5` / `var y 0` only, or also permit bare `x u32 5;`?
7. **Multi-clause comprehensions:** Does `for x in xs, y in ys yield (x, y)` mean nested Cartesian product or parallel `zip`?
8. **`select` naming:** `filter`/`reject` + `select` (index gathering), or `select`/`reject` + `gather`/`pick`?
9. **Number tower edge details:** Rational literal (`1r3`, `1|180`, or none); explicit exact-to-inexact requirement; affine units (`degC` vs. Kelvin).
10. **Version type placement:** Ordered scalar outside the number tower vs. inside; `post` rank; banning leading zeros (`rc01`); `+build` equality-only + `semver_precedence(a, b)`.
11. **Headerless binary `import`:** Path-with-extension (`import "path/lib.a"`) vs. logical module name on flat search path (`import "net/http"`).
12. **Mixed-direction comparison chain lint:** Keep `a < b > c` legal as `(a < b) and (b > c)` with an optional lint warning?

None of these twelve forks threatens the core architecture. The twelve footguns of C have clear, tested answers; the precedence ladder stands intact; inline assembly connects straight to the hardware; and the portable assembler is back in the programmer's hands.

## Volume 2: The C4 Programming System

You have the language. You do not yet have a system, and the system is where most of the hours of a programmer's life are spent. **Volume 2, *The C4 Programming System*, is the other half of this work**, written for the same two readers as this one: the student in a first year of computer science, and the programmer who left a PDP-11 in 1979 and has just arrived.

It starts where the compiler stops. How does one compiled file call another, and how can the binary itself say what it contains? How are programs built out of modules, and run safely on many processors at once? What happens between the kernel and `main`? Which routines does a compiler call behind your back, and how do you make it stop?

Then it rebuilds the C library. Errors that cannot be ignored. Numbers read from text that say when they do not fit. Files saved so that a power cut cannot empty them. Time that does not run backwards. A mathematics library that is simply there, with one `sin` for every kind of number, and costs nothing until you use it. It shows what D. J. Bernstein and the author of skalibs got right, and where their work can be taken further.

And it keeps this volume's promise all the way down. C4 code can live beside C's own startup code and library without a quarrel, or run with no runtime at all, not one byte you did not write. No quaternions used, none paid for.

Read Volume 1 to write C4. Read Volume 2 to build with it.

<!-- web-nav-bot -->
---

[← Chapter 11 — The Representation Floor: Cooperative Inline Assembly](11-inline-asm.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Quick Reference Card: C4 for C Programmers →](13-quick-reference.html)
<!-- /web-nav-bot -->
