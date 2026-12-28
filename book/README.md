# The C4 Programming Language

Explosively powerful. Who needs footguns when you have C4? (18 documents)

<small>Created: December 2026 · Updated: 2026-12-28</small>

*The C4 Programming Language* is the complete architectural narrative of C4,
a systems programming language evolved directly from standard C. Starting from the disappearance
of low-level fun and power under weaponized undefined behavior and nanny-language abstractions,
the book catalogs the twelve structural footguns of C, sets out seven founding principles, and walks
chapter by chapter through every mechanism C4 introduces to fix C without surrendering the machine.

C4 is defined by its HyperBNF grammar: the grammar is the standard, and the book tells how that became
practical again after yacc. Topics include the five orthogonal representation axes, the fifteen-tier monotonic operator
precedence ladder (the crown jewel of the language), syntax ergonomics that earn their keep,
disciplined early-C `tunion` overlays and linear views, refinement types and capacity-derived
mobility, the static number stack (Scheme tower, COBOL `PIC` decimal fixed-point, F# erased
units, and parameterized algebras), zero-hidden-allocation functional combinators, guaranteed
dead-code elimination, special forms as in Lisp (loops built on assembly, new control structures of
your own, HBNF grammars for little languages, hybrid linkable fexprs), cooperative semantic inline
assembly, and modules, concurrency and reflection.

---

## Download

| Format | Link | Created | Updated |
|---|---|---|---|
| PDF | [the-c4-programming-language.pdf](the-c4-programming-language.pdf) | 2026-12-10 | 2026-12-28 |
| PDF with covers | [the-c4-programming-language-full.pdf](the-c4-programming-language-full.pdf) | 2026-12-10 | 2026-12-28 |
| HTML | [the-c4-programming-language.html](the-c4-programming-language.html) | 2026-12-10 | 2026-12-28 |

## Contents

**[The Two Volumes](the-c4-programming-language.html#ch-contents)**: The chapters of both volumes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Introduction: Where Did the Fun and Power Go?](the-c4-programming-language.html#ch-00-intro)**: Where the fun and power of C went under weaponized UB and nanny abstractions, and how C4 was designed to take the machine back.

<small>Created: 2026-12-10 · Updated: 2026-12-28</small>

**[Chapter 1: The Twelve Footguns of C](the-c4-programming-language.html#ch-01-twelve-footguns)**: The twelve structural footguns of C (from March 29, 2026) and why existing successors (D, Zig, Rust, C3, Odin) missed the complete mark.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 2: The Founding Principles](the-c4-programming-language.html#ch-02-principles)**: The seven founding principles of C4: representation vs. logic, the One Law, C-baseline, hardware honesty, ACM parity, Debuggable Not Preventive, and value-to-view-to-asm descent.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 3: Representation in the Type: The Five Axes](the-c4-programming-language.html#ch-03-representation)**: What a type system is for, bitN raw storage, five orthogonal type axes, byte order in the type (le, be, pdp, bytes), honest wrapping integers, curly aspect escape hatches, and distinct nominal types.

<small>Created: 2026-12-10 · Updated: 2026-12-28</small>

**[Chapter 4: The Crown Jewel: The Operator Precedence Ladder](the-c4-programming-language.html#ch-04-precedence)**: The crown jewel: the fifteen-tier monotonic precedence ladder, Unix V4-V7 vs. 32V/SysIII compiler forensics, tight unary minus (Excel/trit ruling), typed exponent lowering, mini-folds, PARI/GP validation, and The Bracketizer.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 5: Syntax Niceties That Pay Rent](the-c4-programming-language.html#ch-05-syntax-niceties)**: Splitting is/=/ :=, <> inequality, inclusive .. and exclusive ... ranges, @x and prefix !r references, progn blocks, K&R juxtaposed initializers, (T){...} constructors, spiral-rule abolition, c4ver, and first-class v-prefix versions.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 6: Tunion, Match, and Disciplined Early-C Overlays](the-c4-programming-language.html#ch-06-tunion-overlays)**: Recovering earliest C zero-copy overlay power without its footguns: layout-explicit tunion, shared Plan 9 anonymous headers, linear as views, MMIO as pinned views, quarantined union, and switch vs. match symmetry.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 7: Refinements, Storage, Mobility, and Honest Strings](the-c4-programming-language.html#ch-07-refinements-storage-strings)**: Checked-once-then-trusted refinement types, the Violation Law, unified [min..max]T storage brackets, capacity-derived pinned/movable mobility, Dargent container layouts, and the four-rung string ladder.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 8: The Number Stack: Tower, COBOL PIC, Units, and Algebras](the-c4-programming-language.html#ch-08-number-stack)**: Static Scheme number tower with promote and visible allocators, COBOL PIC decimal fixed-point and rounding modes, F# erased compile-time units with rational exponents, and parameterized algebras with optimizer law flags.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 9: Functional Programming Without Hidden Allocation](the-c4-programming-language.html#ch-09-functional)**: Bracketless where generics, pure combinators (map, filter, reject, fold, reduce) with guaranteed single-pass fusion, for...fold accumulation loops, for...yield comprehensions, opt-in lazy/collect, stackless unfold generators, and tail calls.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 10: Killing the Preprocessor: DCE and Comptime](the-c4-programming-language.html#ch-10-comptime-fexprs)**: Guaranteed dead-code elimination on named constants, parse-don't-resolve compile_ conditionals and modal notation, three-level inlining policy, and questions a type can answer about itself.

<small>Created: 2026-12-10 · Updated: 2026-12-23</small>

**[Chapter 11: The Representation Floor: Cooperative Inline Assembly](the-c4-programming-language.html#ch-11-inline-asm)**: Cooperative semantic inline assembly: architecture-tagged blocks with mandatory else fallbacks, names-are-addresses, opcode-inferred clobbers, %scratch0, calls inside asm, and SIMD/atomics as asm functions.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Chapter 12: Special Forms: The Piece of Lisp That C Never Had](the-c4-programming-language.html#ch-10a-special-forms)**: Special forms as in Lisp: loops written as operatives over asm and IR, new control structures without call/cc, HBNF grammars for little languages, hybrid linkable fexprs, and decompile.

<small>Created: 2026-12-23 · Updated: 2026-12-23</small>

**[Chapter 13: The Grammar Is the Standard](the-c4-programming-language.html#ch-10b-grammar)**: The HyperBNF grammar is the specification: the rise and fall of yacc, context introduced in controlled ways, and compact grammars for C++, COBOL and ALGOL 68, and every C since 1979 with its preprocessor.

<small>Created: 2026-12-23 · Updated: 2026-12-23</small>

**[Chapter 14: Modules, Concurrency, and Whole-Program Debuggability](the-c4-programming-language.html#ch-12-modules-concurrency-debug)**: Modules without header guards, optimization signatures, concurrency in the type, and the codebase graph.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Afterword: From Chronicle to Compiler](the-c4-programming-language.html#ch-13-afterword)**: Three converging implementation tracks (HyperBNF core C4, edgewise PCC over Research Unix V7, and direct LLVM backend).

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

**[Quick Reference Card: C4 for C Programmers](the-c4-programming-language.html#ch-14-quick-reference)**: Back-of-book C-to-C4 quick reference card: side-by-side translation table, 15-tier precedence ladder, five type axes, desugaring cheat sheet, and forbidden C traps.

<small>Created: 2026-12-10 · Updated: 2026-12-10</small>

