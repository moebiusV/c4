# C4

*Explosively powerful. Who needs footguns when you have C4?*

**C4** is a systems programming language evolved from standard C, separating **physical representation** (size, layout, endianness, overflow policy, storage) from **logical constraints** (refinement types, layout-explicit `tunion` overlays, linear views), repairing C's operator precedence and preprocessor hazards, and keeping every fact about representation knowable from the type.

**Status:** specification and HBNF grammars (revision 0.1). No compiler backend yet: the AST will later be wired to LLVM (and translated to C99/C++, Rust, Zig, Ada, and other targets through [HyperBNF](https://github.com/moebiusV/hbnf)).

## Governing Rule

> **Start from standard C, then modify it to fit the C4 specification.**

Where the C4 specification is silent, standard C semantics win; where the C4 specification speaks, it wins. This keeps Core C4 concrete, immediately parseable by an HBNF grammar evolved from `c99.hbnf`, and trivially lowerable to C99 during bootstrap before LLVM code generation is wired up.

## Key Properties

- **Representation vs. logic split:** Representation lives in type adjectives (`u16 be`, `u32 le`, `packed`, `align(N)`, `wrap`/`nowrap`/`sat`/`trap`, `view`, `in heap | static | arena(e)`); logical constraints live in refinement types (`type Pct is u8 nowrap where self in 0..100`) and tagged sum types (`tunion` with exhaustive `match`).
- **Repaired operator & precedence ladder:** Monotonic precedence from tight unary (`~`, `not`, `@`, `!`, `-`, `+`: including `-3^2 = (-3)^2 = 9`), right-associative exponentiation (`^`), shifts (`<<`, `>>`) at the exponent tier, multiplicative, additive, bitwise (`&`, `#`/`⊕`, `|`) *above* comparison, chainable comparisons (`=`, `<>`/`≠`, `<`, `<=`/`≤`, `>`, `>=`/`≥`, `in`), logical keywords (`and`, `xor`, `or`), and right-associative assignment/mini-folds (`:=`/`←`, `+=`, `^=`, `#=`). No `==`, no `?:`, no comma operator.
- **Structural compile-time:** Replaces C's textual preprocessor with `□`-marked compile-time evaluation and parse-don't-resolve conditionals (`□if`, `□when`), plus `◇` operatives.
- **Blocks as expressions:** Braced blocks yield the value of their trailing expression (`progn` semantics); `let` is immutable, `var` is mutable, `const` is compile-time.
- **Debuggable, not preventive:** Chooses *Least Astonishment Given Full Authority* over forced monadic/`Io` parameter threading: persisting the compiler's call, data-flow, and effect graphs (`intrinsic.callers`/`readers`/`writers`/`effects`, `--show-resolved`, `c4 explain`) rather than forbidding ambient state.
- **Disciplined early-C overlays:** `tunion` with layout clauses, Plan 9 anonymous headers, and tracked views recover everything earliest C (V4–V6) allowed in an undisciplined way: with verified layout and zero UB.
- **HBNF integration:** Core C4 serves as HyperBNF's default jet language and Tier-2 lowering AST, so HBNF parsers and grammar helpers compile across C, Rust, Zig, Ada, and future targets from one grammar.

## The C4 Programming Language (Book)

Read online chapter by chapter ([**Web Contents**](book/web/)) or download the 94-page typeset [**PDF (`the-c4-programming-language.pdf`)**](book/the-c4-programming-language.pdf) / the same [**PDF with the front and back covers**](book/the-c4-programming-language-full.pdf) / single-file [**HTML**](book/the-c4-programming-language.html):

- [Introduction: Where Did the Fun and Power Go?](book/web/00-intro.html)
- [Chapter 1: The Twelve Footguns of C](book/web/01-twelve-footguns.html)
- [Chapter 2: The Founding Principles](book/web/02-principles.html)
- [Chapter 3: Representation in the Type: The Five Axes](book/web/03-representation.html)
- [Chapter 4: The Crown Jewel: The Operator Precedence Ladder](book/web/04-precedence.html)
- [Chapter 5: Syntax Niceties That Pay Rent](book/web/05-syntax-niceties.html)
- [Chapter 6: Tunion, Match, and Disciplined Early-C Overlays](book/web/06-tunion-overlays.html)
- [Chapter 7: Refinements, Storage, Mobility, and Honest Strings](book/web/07-refinements-storage-strings.html)
- [Chapter 8: The Number Stack: Tower, COBOL PIC, Units, and Algebras](book/web/08-number-stack.html)
- [Chapter 9: Functional Programming Without Hidden Allocation](book/web/09-functional.html)
- [Chapter 10: Killing the Preprocessor: DCE, Comptime, and Hybrid Fexprs](book/web/10-comptime-fexprs.html)
- [Chapter 11: The ABI: The Interface Travels With the Binary](book/web/11-abi-linkage.html)
- [Chapter 12: The Representation Floor: Cooperative Inline Assembly](book/web/12-inline-asm.html)
- [Chapter 13: Modules, Concurrency, and Whole-Program Debuggability](book/web/13-modules-concurrency-debug.html)
- [Afterword: From Chronicle to Compiler](book/web/14-afterword.html)
- [Quick Reference Card: C4 for C Programmers](book/web/15-quick-reference.html)

## The C4 Programming System (Book)

The companion book: the ABI, debugging, the C runtime and library done right (crt0, c4rt, libc4), runtime profiles down to none at all, the math library and conversions. Its specification is [`spec/c4-system.md`](spec/c4-system.md). Read it online ([**Web Contents**](book-system/web/)) or download the [**PDF**](book-system/the-c4-programming-system.pdf) / [**PDF with covers**](book-system/the-c4-programming-system-full.pdf) / [**HTML**](book-system/the-c4-programming-system.html):

- [Introduction: The Other Half of the System](book-system/web/00-intro.html)
- [Chapter 1: The ABI: The Interface Travels With the Binary](book-system/web/01-abi.html)
- [Chapter 2: Inspecting a Binary](book-system/web/02-inspecting.html)
- [Chapter 3: Debugging](book-system/web/03-debugging.html)
- [Chapter 4: What C's Runtime and Library Do Today](book-system/web/04-c-today.html)
- [Chapter 5: Startup: crt0](book-system/web/05-startup.html)
- [Chapter 6: c4rt: What the Compiler Calls](book-system/web/06-c4rt.html)
- [Chapter 7: Runtime Profiles: From Nothing to Living With C](book-system/web/07-profiles.html)
- [Chapter 8: libc4: Errors and Buffers](book-system/web/08-errors-buffers.html)
- [Chapter 9: Text In and Out: fmt and scan](book-system/web/09-fmt-scan.html)
- [Chapter 10: Files and Temporary Files](book-system/web/10-files.html)
- [Chapter 11: Time, Events, Signals and Processes](book-system/web/11-time-processes.html)
- [Chapter 12: Constant Databases, Trees and Random Numbers](book-system/web/12-cdb-trees-random.html)
- [Chapter 13: The Math Library](book-system/web/13-math.html)
- [Chapter 14: Converting Between Numbers](book-system/web/14-conversions.html)
- [Chapter 15: Lineage: djb, skalibs, and What Changed](book-system/web/15-lineage.html)
- [Afterword: Open Questions](book-system/web/16-open.html)
- [Quick Reference Card: The C4 Programming System](book-system/web/17-quick-reference.html)

## Repository Layout

- [`book/`](book/): ***The C4 Programming Language*** (`buildabook` volume, 90 pages): source chapters, Typst templates, linked GitHub Pages chapters ([`book/web/`](book/web/)), [PDF](book/the-c4-programming-language.pdf), and [HTML](book/the-c4-programming-language.html).
- [`ROADMAP.md`](ROADMAP.md): phased plan from spec & HBNF grammar through HBNF Tier-2 lowering and the LLVM backend.
- [`spec/`](spec/): canonical language specification and provenance:
  - [The specification](spec/c4-v4.md): **canonical unified specification (Revision 4.0)**: single authoritative spec integrating all settled rulings, the precedence ladder, disciplined early-C `tunion` overlays, restored §13 Linkage, guaranteed DCE, C-like modules, number tower / COBOL `PIC` / units / algebras, combinators, reentrancy/SMP, `c4ver`, and open design choices.
- [`grammars/`](grammars/): executable HyperBNF grammars:
  - [The lexical grammar](grammars/c4-core-words.hbnf): tokens (ASCII + Unicode operators, keywords, comments, numbers, strings).
  - [The Core C4 grammar](grammars/c4-core.hbnf): HBNF grammar evolved from C99.
- [`tests/`](tests/): grammar verification scripts and test cases (`tests/check.sh`).

## Licence

The book is licensed under the Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International License (CC BY-NC-ND 4.0), https://creativecommons.org/licenses/by-nc-nd/4.0/; commercial publication, paper editions included, is reserved to the copyright holder. The specification is freely redistributable under the Creative Commons Attribution 4.0 International License (CC BY 4.0), https://creativecommons.org/licenses/by/4.0/. The grammars and tests are software and are under the [ISC licence](LICENSE).
