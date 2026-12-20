# Using C4 on a POSIX System

Where C gets in your way, C4 makes a way. (33 documents)

<small>Created: December 2026 · Updated: 2026-12-20</small>

*Using C4 on a POSIX System* is Volume 2 of two; Volume 1 is *The C4 Programming Language*. It is written
for the first-year computer science student and for the PDP-11 programmer arriving from 1979. It covers
everything around the language: the binary interface, modules and concurrency, inspection and debugging tools, the startup code (crt0),
the compiler's helper routines (c4rt), the runtime profiles from none at all to living beside C,
the library (libc4) with its debt to djb and skalibs, the math library and number conversions.

It is a design book, written ahead of the implementation; library call names are working names.

---

## Download

| Format | Link | Created | Updated |
|---|---|---|---|
| PDF | [using-c4-on-a-posix-system.pdf](using-c4-on-a-posix-system.pdf) | 2026-12-19 | 2026-12-20 |
| PDF with covers | [using-c4-on-a-posix-system-full.pdf](using-c4-on-a-posix-system-full.pdf) | 2026-12-19 | 2026-12-20 |
| HTML | [using-c4-on-a-posix-system.html](using-c4-on-a-posix-system.html) | 2026-12-19 | 2026-12-20 |

## Contents

**[The Two Volumes](using-c4-on-a-posix-system.html#ch-contents)**: The chapters of both volumes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Introduction: The Other Half of the System](using-c4-on-a-posix-system.html#ch-00-intro)**: Who this volume is for, the four promises, and the three names crt0, c4rt and libc4.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 1: libc4: Errors and Buffers](using-c4-on-a-posix-system.html#ch-01-errors-buffers)**: Results in place of errno, buffered output without stdio, and values you must finish.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 2: Text In and Out: fmt and scan](using-c4-on-a-posix-system.html#ch-02-fmt-scan)**: Scanning that reports overflow, formatting that knows its width, and no locale or format strings.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 3: Strings, Memory and Characters](using-c4-on-a-posix-system.html#ch-02a-strings-memory)**: string.h, ctype.h and malloc, with lengths that are known.

<small>Created: 2026-12-20 · Updated: 2026-12-20</small>

**[Chapter 4: Descriptors](using-c4-on-a-posix-system.html#ch-03-descriptors)**: A file descriptor that cannot be closed twice, leaked or read short by accident.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 5: Files and Temporary Files](using-c4-on-a-posix-system.html#ch-04-files)**: Saving a file so that it survives, temporary files that cannot leak, and directories held open.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 6: Terminals and Devices](using-c4-on-a-posix-system.html#ch-05-terminals)**: A terminal mode you cannot forget to restore, and device requests with types.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 7: Users and Privilege](using-c4-on-a-posix-system.html#ch-06-users)**: Account lookups you own, and giving up privilege in one call that cannot be ignored.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 8: Time and Waiting](using-c4-on-a-posix-system.html#ch-07-time)**: Time that does not repeat, deadlines, and waiting for many things.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 9: Signals](using-c4-on-a-posix-system.html#ch-08-signals)**: What a handler may do, checked by the compiler.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 10: Running Programs and Jobs](using-c4-on-a-posix-system.html#ch-09-programs-jobs)**: Starting programs without a shell, and endings you cannot misread.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 11: Talking Between Processes](using-c4-on-a-posix-system.html#ch-10-ipc)**: Broken pipes as errors, socket paths that are never cut short, and passing descriptors.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 12: The Network](using-c4-on-a-posix-system.html#ch-11-network)**: Byte order held by the type, name lookup you own, and deadlines on every call.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 13: Constant Databases, Trees and Random Numbers](using-c4-on-a-posix-system.html#ch-12-cdb-trees-random)**: The constant database, index-based trees, keyed hashing and random numbers.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 14: The Rest of C's Library](using-c4-on-a-posix-system.html#ch-12a-c-rest)**: stdint, limits, assert, setjmp, stdarg: what replaces them.

<small>Created: 2026-12-20 · Updated: 2026-12-20</small>

**[Chapter 15: The Math Library](using-c4-on-a-posix-system.html#ch-13-math)**: Math with no flags, one name per function for every kind of number, and algebras in the library.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 16: Converting Between Numbers](using-c4-on-a-posix-system.html#ch-14-conversions)**: Conversions with named policies and no undefined cases.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 17: Porting a C Program](using-c4-on-a-posix-system.html#ch-14a-porting)**: Moving a C program to C4 one file at a time, working after every step.

<small>Created: 2026-12-20 · Updated: 2026-12-20</small>

**[Chapter 18: The ABI: The Interface Travels With the Binary](using-c4-on-a-posix-system.html#ch-15-abi)**: C linkage by default, interface sections that travel with the binary, the two hashes, dual bodies and versioning.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 19: Modules, Concurrency, and Whole-Program Debuggability](using-c4-on-a-posix-system.html#ch-16-modules-concurrency-debug)**: Modules without header guards, optimization signatures, concurrency in the type, and the codebase graph.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 20: What C's Runtime and Library Do Today](using-c4-on-a-posix-system.html#ch-17-c-today)**: C's startup, hidden helper calls and library habits, and why they cannot simply be left out.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 21: Startup: crt0](using-c4-on-a-posix-system.html#ch-18-startup)**: main with counted arguments, nothing before or after it, and only the startup steps a program needs.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 22: c4rt: What the Compiler Calls](using-c4-on-a-posix-system.html#ch-19-c4rt)**: The compiler's helper routines, the services with a price, notation as sugar over calls, and the trap handler.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 23: Runtime Profiles: From Nothing to Living With C](using-c4-on-a-posix-system.html#ch-20-profiles)**: No runtime, C4's own, or C's: four profiles and the rules that keep C4 and C from colliding.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 24: Inspecting a Binary](using-c4-on-a-posix-system.html#ch-21-inspecting)**: c4 explain, why each routine was linked, differences between releases, and generated C headers.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 25: Debugging](using-c4-on-a-posix-system.html#ch-22-debugging)**: Ordinary tools, trap reports that name the bad value, and debugging with no runtime.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 26: Building](using-c4-on-a-posix-system.html#ch-23-build)**: What make cannot see, one build command, and results remembered by their content.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 27: One Format](using-c4-on-a-posix-system.html#ch-24-format)**: One layout with no settings, printed from the grammar, and mechanical fixes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Chapter 28: Lineage: djb, skalibs, and What Changed](using-c4-on-a-posix-system.html#ch-25-lineage)**: What Bernstein wrote, what skalibs added, and what libc4 changes.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Afterword: Open Questions](using-c4-on-a-posix-system.html#ch-26-open)**: The questions still to be decided.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Conclusion: A System You Can See Into](using-c4-on-a-posix-system.html#ch-27-conclusion)**: What the layers add up to, for the student and for the time traveller.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

**[Quick Reference Card: C4 on POSIX](using-c4-on-a-posix-system.html#ch-28-quick-reference)**: C-to-C4 table, the profiles and the tools.

<small>Created: 2026-12-19 · Updated: 2026-12-19</small>

