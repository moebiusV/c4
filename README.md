# C4

*Explosively powerful. Who needs footguns when you have C4?*

**C4** is a systems programming language evolved from standard C, separating **physical representation** (size, layout, endianness, overflow policy, storage) from **logical constraints** (refinement types, layout-explicit `tunion` overlays, linear views), repairing C's operator precedence and preprocessor hazards, and keeping every fact about representation knowable from the type.

**Status:** specification and HBNF grammars (revision 0.1). No compiler backend yet: the AST will later be wired to LLVM (and translated to C99/C++, Rust, Zig, Ada, and other targets through [HyperBNF](https://github.com/moebiusV/hbnf)).

## Governing Rule

> **Start from standard C, then modify it to fit the C4 specification.**

Where the C4 specification is silent, standard C semantics win; where the C4 specification speaks, it wins. This keeps Core C4 concrete, immediately parseable by an HBNF grammar evolved from `c99.hbnf`, and trivially lowerable to C99 during bootstrap before LLVM code generation is wired up.

## Key Properties

- **The grammar is the standard:** C4 is defined by its [HyperBNF](https://github.com/moebiusV/hbnf) grammar, and parsers are generated from that file, not written from a description of it.
- **Representation vs. logic split:** Representation lives in type adjectives (`u16 be`, `u32 le`, `packed`, `align(N)`, `wrap`/`nowrap`/`sat`/`trap`, `view`, `in heap | static | arena(e)`); logical constraints live in refinement types (`type Pct is u8 nowrap where self in 0..100`) and tagged sum types (`tunion` with exhaustive `match`).
- **Repaired operator & precedence ladder:** Monotonic precedence from tight unary (`~`, `not`, `@`, `!`, `-`, `+`: including `-3^2 = (-3)^2 = 9`), right-associative exponentiation (`^`), shifts (`<<`, `>>`) at the exponent tier, multiplicative, additive, bitwise (`&`, `#`/`⊕`, `|`) *above* comparison, chainable comparisons (`=`, `<>`/`≠`, `<`, `<=`/`≤`, `>`, `>=`/`≥`, `in`), logical keywords (`and`, `xor`, `or`), and right-associative assignment/mini-folds (`:=`/`←`, `+=`, `^=`, `#=`). No `==`, no `?:`, no comma operator.
- **Structural compile-time:** Replaces C's textual preprocessor with `□`-marked compile-time evaluation and parse-don't-resolve conditionals (`□if`, `□when`), plus `◇` operatives.
- **Special forms:** As in Lisp, you can write forms that control the evaluation of their own operands. The loops are special forms over `asm` (including PCC, GCC and LLVM IR), little languages get HBNF grammars (`hbnf { }`), and `decompile` shows what came out.
- **Blocks as expressions:** Braced blocks yield the value of their trailing expression (`progn` semantics); `let` is immutable, `var` is mutable, `const` is compile-time.
- **Debuggable, not preventive:** Chooses *Least Astonishment Given Full Authority* over forced monadic/`Io` parameter threading: persisting the compiler's call, data-flow, and effect graphs (`intrinsic.callers`/`readers`/`writers`/`effects`, `--show-resolved`, `c4 explain`) rather than forbidding ambient state.
- **Disciplined early-C overlays:** `tunion` (say *tun-yon*, rhymes with *onion*) with layout clauses, Plan 9 anonymous headers, and tracked views recover everything earliest C (V4–V6) allowed in an undisciplined way: with verified layout and zero UB.
- **HBNF integration:** Core C4 serves as HyperBNF's default jet language and Tier-2 lowering AST, so HBNF parsers and grammar helpers compile across C, Rust, Zig, Ada, and future targets from one grammar.

## The Books: Two Volumes

Written for a first-year computer science student and for a PDP-11 programmer arriving from 1979.

### Volume 1: The C4 Programming Language

[**Web Contents**](book/web/) · 114-page [**PDF**](book/the-c4-programming-language.pdf) · [**PDF with covers**](book/the-c4-programming-language-full.pdf) · [**HTML**](book/the-c4-programming-language.html)

- [Introduction: Where Did the Fun and Power Go?](book/web/00-intro.html)
- [Chapter 1 — The Twelve Footguns of C](book/web/01-twelve-footguns.html)
- [Chapter 2 — The Founding Principles](book/web/02-principles.html)
- [Chapter 3 — Representation in the Type: The Five Axes](book/web/03-representation.html)
- [Chapter 4 — The Crown Jewel: The Operator Precedence Ladder](book/web/04-precedence.html)
- [Chapter 5 — Syntax Niceties That Pay Rent](book/web/05-syntax-niceties.html)
- [Chapter 6 — Tunion, Match, and Disciplined Early-C Overlays](book/web/06-tunion-overlays.html)
- [Chapter 7 — Refinements, Storage, Mobility, and Honest Strings](book/web/07-refinements-storage-strings.html)
- [Chapter 8 — The Number Stack: Tower, COBOL PIC, Units, and Algebras](book/web/08-number-stack.html)
- [Chapter 9 — Functional Programming Without Hidden Allocation](book/web/09-functional.html)
- [Chapter 10 — Killing the Preprocessor: DCE and Comptime](book/web/10-comptime-fexprs.html)
- [Chapter 11 — Special Forms: The Piece of Lisp That C Never Had](book/web/10a-special-forms.html)
- [Chapter 12 — The Grammar Is the Standard](book/web/10b-grammar.html)
- [Chapter 13 — The Representation Floor: Cooperative Inline Assembly](book/web/11-inline-asm.html)
- [Chapter 14 — Modules, Concurrency, and Whole-Program Debuggability](book/web/12-modules-concurrency-debug.html)
- [Afterword: From Chronicle to Compiler](book/web/13-afterword.html)
- [Quick Reference Card: C4 for C Programmers](book/web/14-quick-reference.html)

### Volume 2: Using C4 on a POSIX System

[**Web Contents**](book/web/system/) · 119-page [**PDF**](book/using-c4-on-a-posix-system.pdf) · [**PDF with covers**](book/using-c4-on-a-posix-system-full.pdf) · [**HTML**](book/using-c4-on-a-posix-system.html)

- [Introduction: The Other Half of the System](book/web/system/00-intro.html)
- [Chapter 1 — libc4: Errors and Buffers](book/web/system/01-errors-buffers.html)
- [Chapter 2 — Text In and Out: fmt and scan](book/web/system/02-fmt-scan.html)
- [Chapter 3 — Strings, Memory and Characters](book/web/system/02a-strings-memory.html)
- [Chapter 4 — Descriptors](book/web/system/03-descriptors.html)
- [Chapter 5 — Files and Temporary Files](book/web/system/04-files.html)
- [Chapter 6 — Terminals and Devices](book/web/system/05-terminals.html)
- [Chapter 7 — Users and Privilege](book/web/system/06-users.html)
- [Chapter 8 — Time and Waiting](book/web/system/07-time.html)
- [Chapter 9 — Signals](book/web/system/08-signals.html)
- [Chapter 10 — Running Programs and Jobs](book/web/system/09-programs-jobs.html)
- [Chapter 11 — Talking Between Processes](book/web/system/10-ipc.html)
- [Chapter 12 — The Network](book/web/system/11-network.html)
- [Chapter 13 — Constant Databases, Trees and Random Numbers](book/web/system/12-cdb-trees-random.html)
- [Chapter 14 — The Rest of C's Library](book/web/system/12a-c-rest.html)
- [Chapter 15 — The Math Library](book/web/system/13-math.html)
- [Chapter 16 — Converting Between Numbers](book/web/system/14-conversions.html)
- [Chapter 17 — Porting a C Program](book/web/system/14a-porting.html)
- [Chapter 18 — Object Files and the Linker](book/web/system/14b-linking.html)
- [Chapter 19 — The ABI: The Interface Travels With the Binary](book/web/system/15-abi.html)
- [Chapter 20 — What C's Runtime and Library Do Today](book/web/system/17-c-today.html)
- [Chapter 21 — Startup: crt0](book/web/system/18-startup.html)
- [Chapter 22 — c4rt: What the Compiler Calls](book/web/system/19-c4rt.html)
- [Chapter 23 — Runtime Profiles: From Nothing to Living With C](book/web/system/20-profiles.html)
- [Chapter 24 — Inspecting a Binary](book/web/system/21-inspecting.html)
- [Chapter 25 — Debugging](book/web/system/22-debugging.html)
- [Chapter 26 — Building](book/web/system/23-build.html)
- [Chapter 27 — One Format](book/web/system/24-format.html)
- [Chapter 28 — Lineage: djb, skalibs, and What Changed](book/web/system/25-lineage.html)
- [Conclusion: A System You Can See Into](book/web/system/27-conclusion.html)
- [Quick Reference Card: C4 on POSIX](book/web/system/28-quick-reference.html)

## Repository Layout

- [`book/`](book/): the two books, built with `buildabook`: source chapters, Typst templates and linked GitHub Pages chapters. Volume 1, ***The C4 Programming Language*** (114 pages): [web](book/web/), [PDF](book/the-c4-programming-language.pdf), [HTML](book/the-c4-programming-language.html). Volume 2, ***Using C4 on a POSIX System*** (119 pages): [web](book/web/system/), [PDF](book/using-c4-on-a-posix-system.pdf), [HTML](book/using-c4-on-a-posix-system.html).
- [`ROADMAP.md`](ROADMAP.md): phased plan from spec & HBNF grammar through HBNF Tier-2 lowering and the LLVM backend.
- [`spec/`](spec/): canonical language specification and provenance:
  - [The specification](spec/c4-v4.md): **canonical unified specification (Revision 4.0)**: single authoritative spec integrating all settled rulings, the precedence ladder, disciplined early-C `tunion` overlays, restored §13 Linkage, guaranteed DCE, C-like modules, number tower / COBOL `PIC` / units / algebras, combinators, reentrancy/SMP, `c4ver`, and open design choices.
- [`grammars/`](grammars/): executable HyperBNF grammars:
  - [The lexical grammar](grammars/c4-core-words.hbnf): tokens (ASCII + Unicode operators, keywords, comments, numbers, strings).
  - [The Core C4 grammar](grammars/c4-core.hbnf): HBNF grammar evolved from C99.
- [`tests/`](tests/): grammar verification scripts and test cases (`tests/check.sh`).

## Licence

The book is licensed under the Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International License (CC BY-NC-ND 4.0), https://creativecommons.org/licenses/by-nc-nd/4.0/; commercial publication, paper editions included, is reserved to the copyright holder. The specification is freely redistributable under the Creative Commons Attribution 4.0 International License (CC BY 4.0), https://creativecommons.org/licenses/by/4.0/. The grammars and tests are software and are under the [ISC licence](LICENSE).
