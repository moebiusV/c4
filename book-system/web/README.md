# The C4 Programming System

*Pay for what you use.*

Read the book online chapter by chapter below, or download the typeset [**PDF (the-c4-programming-system.pdf)**](../the-c4-programming-system.pdf) or single-file [**HTML**](../the-c4-programming-system.html). Back to [C4 Home](../../).

## Chapters

- [**Introduction: The Other Half of the System**](00-intro.html): What a programming system is, the four requirements, and the three words crt0, c4rt and libc4.
- [**Chapter 1 — The ABI: The Interface Travels With the Binary**](01-abi.html): C linkage by default, interface sections that travel with the binary, the two hashes, dual bodies and versioning.
- [**Chapter 2 — Inspecting a Binary**](02-inspecting.html): c4 explain, why each routine was linked, ABI differences between releases, and generated C headers.
- [**Chapter 3 — Debugging**](03-debugging.html): Ordinary tools, trap reports that name the bad value, the codebase graph, and reflection linked only when used.
- [**Chapter 4 — What C's Runtime and Library Do Today**](04-c-today.html): C's startup, hidden helper calls and library habits, and why they cannot simply be left out.
- [**Chapter 5 — Startup: crt0**](05-startup.html): main with counted arguments, nothing before or after it, and only the startup steps a program needs.
- [**Chapter 6 — c4rt: What the Compiler Calls**](06-c4rt.html): The compiler's helper routines, the facilities with a price, syntax as sugar over calls, and the trap handler.
- [**Chapter 7 — Runtime Profiles: From Nothing to Living With C**](07-profiles.html): No runtime, C4's own, or C's: four profiles and the rules that keep C4 and C from colliding.
- [**Chapter 8 — libc4: Errors and Buffers**](08-errors-buffers.html): Results in place of errno, buffered output without stdio, and linear values.
- [**Chapter 9 — Text In and Out: fmt and scan**](09-fmt-scan.html): Scanning that reports overflow, formatting that knows its width, and no locale or format strings.
- [**Chapter 10 — Files and Temporary Files**](10-files.html): Saving a file so that it survives, temporary files that cannot leak, and directory descriptors.
- [**Chapter 11 — Time, Events, Signals and Processes**](11-time-processes.html): TAI time, deadlines, iopause and selfpipe, and running programs without a shell.
- [**Chapter 12 — Constant Databases, Trees and Random Numbers**](12-cdb-trees-random.html): The constant database, index-based trees, keyed hashing and random numbers.
- [**Chapter 13 — The Math Library**](13-math.html): Math in reach without flags, one name per function over every number type, and algebras in the library.
- [**Chapter 14 — Converting Between Numbers**](14-conversions.html): Conversions with named policies and no undefined cases.
- [**Chapter 15 — Lineage: djb, skalibs, and What Changed**](15-lineage.html): What djb wrote, what skalibs added, and what libc4 changes.
- [**Afterword: Open Questions**](16-open.html): The questions still to be decided.
- [**Quick Reference Card: The C4 Programming System**](17-quick-reference.html): C-to-C4 table, the profiles and the tools.
