# The C4 Programming System

Pay for what you use. Link nothing you did not ask for. (18 documents)

<small>Created: December 2026 · Updated: 2026-12-19</small>

*The C4 Programming System* is the companion to *The C4 Programming Language*. It covers everything
around the language: the binary interface, inspection and debugging tools, the startup code (crt0),
the compiler's helper routines (c4rt), the runtime profiles from none at all to living beside C,
the library (libc4) with its debt to djb and skalibs, the math library and number conversions.

It is a design book, written ahead of the implementation; library call names are working names.

---

## Download

| Format | Link | Created | Updated |
|---|---|---|---|
| PDF | [the-c4-programming-system.pdf](the-c4-programming-system.pdf) | 2026-12-19 | 2026-12-19 |
| PDF with covers | [the-c4-programming-system-full.pdf](the-c4-programming-system-full.pdf) | 2026-12-19 | 2026-12-19 |
| HTML | [the-c4-programming-system.html](the-c4-programming-system.html) | 2026-12-19 | 2026-12-19 |

## Contents

**[Introduction: The Other Half of the System](the-c4-programming-system.html#ch-00-intro)**: What a programming system is, the four requirements, and the three words crt0, c4rt and libc4.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 1: The ABI: The Interface Travels With the Binary](the-c4-programming-system.html#ch-01-abi)**: C linkage by default, interface sections that travel with the binary, the two hashes, dual bodies and versioning.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 2: Inspecting a Binary](the-c4-programming-system.html#ch-02-inspecting)**: c4 explain, why each routine was linked, ABI differences between releases, and generated C headers.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 3: Debugging](the-c4-programming-system.html#ch-03-debugging)**: Ordinary tools, trap reports that name the bad value, the codebase graph, and reflection linked only when used.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 4: What C's Runtime and Library Do Today](the-c4-programming-system.html#ch-04-c-today)**: C's startup, hidden helper calls and library habits, and why they cannot simply be left out.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 5: Startup: crt0](the-c4-programming-system.html#ch-05-startup)**: main with counted arguments, nothing before or after it, and only the startup steps a program needs.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 6: c4rt: What the Compiler Calls](the-c4-programming-system.html#ch-06-c4rt)**: The compiler's helper routines, the facilities with a price, syntax as sugar over calls, and the trap handler.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 7: Runtime Profiles: From Nothing to Living With C](the-c4-programming-system.html#ch-07-profiles)**: No runtime, C4's own, or C's: four profiles and the rules that keep C4 and C from colliding.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 8: libc4: Errors and Buffers](the-c4-programming-system.html#ch-08-errors-buffers)**: Results in place of errno, buffered output without stdio, and linear values.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 9: Text In and Out: fmt and scan](the-c4-programming-system.html#ch-09-fmt-scan)**: Scanning that reports overflow, formatting that knows its width, and no locale or format strings.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 10: Files and Temporary Files](the-c4-programming-system.html#ch-10-files)**: Saving a file so that it survives, temporary files that cannot leak, and directory descriptors.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 11: Time, Events, Signals and Processes](the-c4-programming-system.html#ch-11-time-processes)**: TAI time, deadlines, iopause and selfpipe, and running programs without a shell.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 12: Constant Databases, Trees and Random Numbers](the-c4-programming-system.html#ch-12-cdb-trees-random)**: The constant database, index-based trees, keyed hashing and random numbers.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 13: The Math Library](the-c4-programming-system.html#ch-13-math)**: Math in reach without flags, one name per function over every number type, and algebras in the library.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 14: Converting Between Numbers](the-c4-programming-system.html#ch-14-conversions)**: Conversions with named policies and no undefined cases.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 15: Lineage: djb, skalibs, and What Changed](the-c4-programming-system.html#ch-15-lineage)**: What djb wrote, what skalibs added, and what libc4 changes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Afterword: Open Questions](the-c4-programming-system.html#ch-16-open)**: The questions still to be decided.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Quick Reference Card: The C4 Programming System](the-c4-programming-system.html#ch-17-quick-reference)**: C-to-C4 table, the profiles and the tools.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

