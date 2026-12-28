# The C4 Programming Language

*Explosively powerful. Give me back my portable assembler.*

Read online chapter by chapter below, or download the typeset [**PDF**](../the-c4-programming-language.pdf) or single-file [**HTML**](../the-c4-programming-language.html). Back to [C4 Home](../../).

## Chapters

- [**The Two Volumes**](contents.html): The chapters of both volumes.
- [**Introduction: Where Did the Fun and Power Go?**](00-intro.html): Where the fun and power of C went under weaponized UB and nanny abstractions, and how C4 was designed to take the machine back.
- [**Chapter 1 — The Twelve Footguns of C**](01-twelve-footguns.html): The twelve structural footguns of C (from March 29, 2026) and why existing successors (D, Zig, Rust, C3, Odin) missed the complete mark.
- [**Chapter 2 — The Founding Principles**](02-principles.html): The seven founding principles of C4: representation vs. logic, the One Law, C-baseline, hardware honesty, ACM parity, Debuggable Not Preventive, and value-to-view-to-asm descent.
- [**Chapter 3 — Representation in the Type: The Five Axes**](03-representation.html): What a type system is for, bitN raw storage, five orthogonal type axes, byte order in the type (le, be, pdp, bytes), honest wrapping integers, curly aspect escape hatches, and distinct nominal types.
- [**Chapter 4 — The Crown Jewel: The Operator Precedence Ladder**](04-precedence.html): The crown jewel: the fifteen-tier monotonic precedence ladder, Unix V4-V7 vs. 32V/SysIII compiler forensics, tight unary minus (Excel/trit ruling), typed exponent lowering, mini-folds, PARI/GP validation, and The Bracketizer.
- [**Chapter 5 — Syntax Niceties That Pay Rent**](05-syntax-niceties.html): Splitting is/=/ :=, <> inequality, inclusive .. and exclusive ... ranges, @x and prefix !r references, progn blocks, K&R juxtaposed initializers, (T){...} constructors, spiral-rule abolition, c4ver, and first-class v-prefix versions.
- [**Chapter 6 — Tunion, Match, and Disciplined Early-C Overlays**](06-tunion-overlays.html): Recovering earliest C zero-copy overlay power without its footguns: layout-explicit tunion, shared Plan 9 anonymous headers, linear as views, MMIO as pinned views, quarantined union, and switch vs. match symmetry.
- [**Chapter 7 — Refinements, Storage, Mobility, and Honest Strings**](07-refinements-storage-strings.html): Checked-once-then-trusted refinement types, the Violation Law, unified [min..max]T storage brackets, capacity-derived pinned/movable mobility, Dargent container layouts, and the four-rung string ladder.
- [**Chapter 8 — The Number Stack: Tower, COBOL PIC, Units, and Algebras**](08-number-stack.html): Static Scheme number tower with promote and visible allocators, COBOL PIC decimal fixed-point and rounding modes, F# erased compile-time units with rational exponents, and parameterized algebras with optimizer law flags.
- [**Chapter 9 — Functional Programming Without Hidden Allocation**](09-functional.html): Bracketless where generics, pure combinators (map, filter, reject, fold, reduce) with guaranteed single-pass fusion, for...fold accumulation loops, for...yield comprehensions, opt-in lazy/collect, stackless unfold generators, and tail calls.
- [**Chapter 10 — Killing the Preprocessor: DCE and Comptime**](10-comptime-fexprs.html): Guaranteed dead-code elimination on named constants, parse-don't-resolve compile_ conditionals and modal notation, three-level inlining policy, and questions a type can answer about itself.
- [**Chapter 11 — The Representation Floor: Cooperative Inline Assembly**](11-inline-asm.html): Cooperative semantic inline assembly: architecture-tagged blocks with mandatory else fallbacks, names-are-addresses, opcode-inferred clobbers, %scratch0, calls inside asm, and SIMD/atomics as asm functions.
- [**Chapter 12 — Special Forms: The Piece of Lisp That C Never Had**](10a-special-forms.html): Special forms as in Lisp: loops written as operatives over asm and IR, new control structures without call/cc, HBNF grammars for little languages, hybrid linkable fexprs, and decompile.
- [**Chapter 13 — The Grammar Is the Standard**](10b-grammar.html): The HyperBNF grammar is the specification: the rise and fall of yacc, context introduced in controlled ways, and compact grammars for C++, COBOL and ALGOL 68, and every C since 1979 with its preprocessor.
- [**Chapter 14 — Modules, Concurrency, and Whole-Program Debuggability**](12-modules-concurrency-debug.html): Modules without header guards, optimization signatures, concurrency in the type, and the codebase graph.
- [**Afterword: From Chronicle to Compiler**](13-afterword.html): Three converging implementation tracks (HyperBNF core C4, edgewise PCC over Research Unix V7, and direct LLVM backend).
- [**Quick Reference Card: C4 for C Programmers**](14-quick-reference.html): Back-of-book C-to-C4 quick reference card: side-by-side translation table, 15-tier precedence ladder, five type axes, desugaring cheat sheet, and forbidden C traps.
