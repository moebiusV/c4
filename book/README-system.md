# Learning C4 System Programming

Pay for what you use. Link nothing you did not ask for. (23 documents)

<small>Created: December 2026 · Updated: 2026-12-19</small>

*Learning C4 System Programming* is Volume 2 of two; Volume 1 is *The C4 Programming Language*. It is written
for the first-year computer science student and for the PDP-11 programmer arriving from 1979. It covers
everything around the language: the binary interface, modules and concurrency, inspection and debugging tools, the startup code (crt0),
the compiler's helper routines (c4rt), the runtime profiles from none at all to living beside C,
the library (libc4) with its debt to djb and skalibs, the math library and number conversions.

It is a design book, written ahead of the implementation; library call names are working names.

---

## Download

| Format | Link | Created | Updated |
|---|---|---|---|
| PDF | [learning-c4-system-programming.pdf](learning-c4-system-programming.pdf) | 2026-12-19 | 2026-12-19 |
| PDF with covers | [learning-c4-system-programming-full.pdf](learning-c4-system-programming-full.pdf) | 2026-12-19 | 2026-12-19 |
| HTML | [learning-c4-system-programming.html](learning-c4-system-programming.html) | 2026-12-19 | 2026-12-19 |

## Contents

**[The Two Volumes](learning-c4-system-programming.html#ch-contents)**: The chapters of both volumes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Introduction: The Other Half of the System](learning-c4-system-programming.html#ch-00-intro)**: Who this volume is for, the four promises, and the three names crt0, c4rt and libc4.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 1: The ABI: The Interface Travels With the Binary](learning-c4-system-programming.html#ch-01-abi)**: C linkage by default, interface sections that travel with the binary, the two hashes, dual bodies and versioning.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 2: Modules, Concurrency, and Whole-Program Debuggability](learning-c4-system-programming.html#ch-02-modules-concurrency-debug)**: Modules without header guards, optimization signatures, concurrency in the type, and the codebase graph.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 3: Inspecting a Binary](learning-c4-system-programming.html#ch-03-inspecting)**: c4 explain, why each routine was linked, differences between releases, and generated C headers.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 4: Debugging](learning-c4-system-programming.html#ch-04-debugging)**: Ordinary tools, trap reports that name the bad value, and debugging with no runtime.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 5: Building](learning-c4-system-programming.html#ch-05-build)**: What make cannot see, one build command, and results remembered by their content.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 6: One Format](learning-c4-system-programming.html#ch-06-format)**: One layout with no settings, printed from the grammar, and mechanical fixes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 7: What C's Runtime and Library Do Today](learning-c4-system-programming.html#ch-07-c-today)**: C's startup, hidden helper calls and library habits, and why they cannot simply be left out.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 8: Startup: crt0](learning-c4-system-programming.html#ch-08-startup)**: main with counted arguments, nothing before or after it, and only the startup steps a program needs.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 9: c4rt: What the Compiler Calls](learning-c4-system-programming.html#ch-09-c4rt)**: The compiler's helper routines, the services with a price, notation as sugar over calls, and the trap handler.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 10: Runtime Profiles: From Nothing to Living With C](learning-c4-system-programming.html#ch-10-profiles)**: No runtime, C4's own, or C's: four profiles and the rules that keep C4 and C from colliding.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 11: libc4: Errors and Buffers](learning-c4-system-programming.html#ch-11-errors-buffers)**: Results in place of errno, buffered output without stdio, and values you must finish.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 12: Text In and Out: fmt and scan](learning-c4-system-programming.html#ch-12-fmt-scan)**: Scanning that reports overflow, formatting that knows its width, and no locale or format strings.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 13: Files and Temporary Files](learning-c4-system-programming.html#ch-13-files)**: Saving a file so that it survives, temporary files that cannot leak, and directories held open.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 14: Time, Events, Signals and Processes](learning-c4-system-programming.html#ch-14-time-processes)**: Time that does not repeat, deadlines, signals as input, and running programs without a shell.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 15: Constant Databases, Trees and Random Numbers](learning-c4-system-programming.html#ch-15-cdb-trees-random)**: The constant database, index-based trees, keyed hashing and random numbers.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 16: The Math Library](learning-c4-system-programming.html#ch-16-math)**: Math with no flags, one name per function for every kind of number, and algebras in the library.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 17: Converting Between Numbers](learning-c4-system-programming.html#ch-17-conversions)**: Conversions with named policies and no undefined cases.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 18: Lineage: djb, skalibs, and What Changed](learning-c4-system-programming.html#ch-18-lineage)**: What Bernstein wrote, what skalibs added, and what libc4 changes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Afterword: Open Questions](learning-c4-system-programming.html#ch-19-open)**: The questions still to be decided.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Conclusion: A System You Can See Into](learning-c4-system-programming.html#ch-20-conclusion)**: What the layers add up to, for the student and for the time traveller.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Quick Reference Card: C4 System Programming](learning-c4-system-programming.html#ch-21-quick-reference)**: C-to-C4 table, the profiles and the tools.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

