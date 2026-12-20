# Learning C4 System Programming

*Pay for what you use.*

Read online chapter by chapter below, or download the typeset [**PDF**](../../learning-c4-system-programming.pdf) or single-file [**HTML**](../../learning-c4-system-programming.html). Back to [C4 Home](../../../).

## Chapters

- [**The Two Volumes**](contents.html): The chapters of both volumes.
- [**Introduction: The Other Half of the System**](00-intro.html): Who this volume is for, the four promises, and the three names crt0, c4rt and libc4.
- [**Chapter 1 — The ABI: The Interface Travels With the Binary**](01-abi.html): C linkage by default, interface sections that travel with the binary, the two hashes, dual bodies and versioning.
- [**Chapter 2 — Modules, Concurrency, and Whole-Program Debuggability**](02-modules-concurrency-debug.html): Modules without header guards, optimization signatures, concurrency in the type, and the codebase graph.
- [**Chapter 3 — Inspecting a Binary**](03-inspecting.html): c4 explain, why each routine was linked, differences between releases, and generated C headers.
- [**Chapter 4 — Debugging**](04-debugging.html): Ordinary tools, trap reports that name the bad value, and debugging with no runtime.
- [**Chapter 5 — What C's Runtime and Library Do Today**](05-c-today.html): C's startup, hidden helper calls and library habits, and why they cannot simply be left out.
- [**Chapter 6 — Startup: crt0**](06-startup.html): main with counted arguments, nothing before or after it, and only the startup steps a program needs.
- [**Chapter 7 — c4rt: What the Compiler Calls**](07-c4rt.html): The compiler's helper routines, the services with a price, notation as sugar over calls, and the trap handler.
- [**Chapter 8 — Runtime Profiles: From Nothing to Living With C**](08-profiles.html): No runtime, C4's own, or C's: four profiles and the rules that keep C4 and C from colliding.
- [**Chapter 9 — libc4: Errors and Buffers**](09-errors-buffers.html): Results in place of errno, buffered output without stdio, and values you must finish.
- [**Chapter 10 — Text In and Out: fmt and scan**](10-fmt-scan.html): Scanning that reports overflow, formatting that knows its width, and no locale or format strings.
- [**Chapter 11 — Files and Temporary Files**](11-files.html): Saving a file so that it survives, temporary files that cannot leak, and directories held open.
- [**Chapter 12 — Time, Events, Signals and Processes**](12-time-processes.html): Time that does not repeat, deadlines, signals as input, and running programs without a shell.
- [**Chapter 13 — Constant Databases, Trees and Random Numbers**](13-cdb-trees-random.html): The constant database, index-based trees, keyed hashing and random numbers.
- [**Chapter 14 — The Math Library**](14-math.html): Math with no flags, one name per function for every kind of number, and algebras in the library.
- [**Chapter 15 — Converting Between Numbers**](15-conversions.html): Conversions with named policies and no undefined cases.
- [**Chapter 16 — Lineage: djb, skalibs, and What Changed**](16-lineage.html): What Bernstein wrote, what skalibs added, and what libc4 changes.
- [**Afterword: Open Questions**](17-open.html): The questions still to be decided.
- [**Conclusion: A System You Can See Into**](18-conclusion.html): What the layers add up to, for the student and for the time traveller.
- [**Quick Reference Card: C4 System Programming**](19-quick-reference.html): C-to-C4 table, the profiles and the tools.
