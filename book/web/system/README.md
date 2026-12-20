# Using C4 on a POSIX System

*Where C gets in your way, C4 makes a way.*

Read online chapter by chapter below, or download the typeset [**PDF**](../../using-c4-on-a-posix-system.pdf) or single-file [**HTML**](../../using-c4-on-a-posix-system.html). Back to [C4 Home](../../../).

## Chapters

- [**The Two Volumes**](contents.html): The chapters of both volumes.
- [**Introduction: The Other Half of the System**](00-intro.html): Who this volume is for, the four promises, and the three names crt0, c4rt and libc4.
- [**Chapter 1 — libc4: Errors and Buffers**](01-errors-buffers.html): Results in place of errno, buffered output without stdio, and values you must finish.
- [**Chapter 2 — Text In and Out: fmt and scan**](02-fmt-scan.html): Scanning that reports overflow, formatting that knows its width, and no locale or format strings.
- [**Chapter 3 — Strings, Memory and Characters**](02a-strings-memory.html): string.h, ctype.h and malloc, with lengths that are known.
- [**Chapter 4 — Descriptors**](03-descriptors.html): A file descriptor that cannot be closed twice, leaked or read short by accident.
- [**Chapter 5 — Files and Temporary Files**](04-files.html): Saving a file so that it survives, temporary files that cannot leak, and directories held open.
- [**Chapter 6 — Terminals and Devices**](05-terminals.html): A terminal mode you cannot forget to restore, and device requests with types.
- [**Chapter 7 — Users and Privilege**](06-users.html): Account lookups you own, and giving up privilege in one call that cannot be ignored.
- [**Chapter 8 — Time and Waiting**](07-time.html): Time that does not repeat, deadlines, and waiting for many things.
- [**Chapter 9 — Signals**](08-signals.html): What a handler may do, checked by the compiler.
- [**Chapter 10 — Running Programs and Jobs**](09-programs-jobs.html): Starting programs without a shell, and endings you cannot misread.
- [**Chapter 11 — Talking Between Processes**](10-ipc.html): Broken pipes as errors, socket paths that are never cut short, and passing descriptors.
- [**Chapter 12 — The Network**](11-network.html): Byte order held by the type, name lookup you own, and deadlines on every call.
- [**Chapter 13 — Constant Databases, Trees and Random Numbers**](12-cdb-trees-random.html): The constant database, index-based trees, keyed hashing and random numbers.
- [**Chapter 14 — The Rest of C's Library**](12a-c-rest.html): stdint, limits, assert, setjmp, stdarg: what replaces them.
- [**Chapter 15 — The Math Library**](13-math.html): Math with no flags, one name per function for every kind of number, and algebras in the library.
- [**Chapter 16 — Converting Between Numbers**](14-conversions.html): Conversions with named policies and no undefined cases.
- [**Chapter 17 — Porting a C Program**](14a-porting.html): Moving a C program to C4 one file at a time, working after every step.
- [**Chapter 18 — The ABI: The Interface Travels With the Binary**](15-abi.html): C linkage by default, interface sections that travel with the binary, the two hashes, dual bodies and versioning.
- [**Chapter 19 — Modules, Concurrency, and Whole-Program Debuggability**](16-modules-concurrency-debug.html): Modules without header guards, optimization signatures, concurrency in the type, and the codebase graph.
- [**Chapter 20 — What C's Runtime and Library Do Today**](17-c-today.html): C's startup, hidden helper calls and library habits, and why they cannot simply be left out.
- [**Chapter 21 — Startup: crt0**](18-startup.html): main with counted arguments, nothing before or after it, and only the startup steps a program needs.
- [**Chapter 22 — c4rt: What the Compiler Calls**](19-c4rt.html): The compiler's helper routines, the services with a price, notation as sugar over calls, and the trap handler.
- [**Chapter 23 — Runtime Profiles: From Nothing to Living With C**](20-profiles.html): No runtime, C4's own, or C's: four profiles and the rules that keep C4 and C from colliding.
- [**Chapter 24 — Inspecting a Binary**](21-inspecting.html): c4 explain, why each routine was linked, differences between releases, and generated C headers.
- [**Chapter 25 — Debugging**](22-debugging.html): Ordinary tools, trap reports that name the bad value, and debugging with no runtime.
- [**Chapter 26 — Building**](23-build.html): What make cannot see, one build command, and results remembered by their content.
- [**Chapter 27 — One Format**](24-format.html): One layout with no settings, printed from the grammar, and mechanical fixes.
- [**Chapter 28 — Lineage: djb, skalibs, and What Changed**](25-lineage.html): What Bernstein wrote, what skalibs added, and what libc4 changes.
- [**Afterword: Open Questions**](26-open.html): The questions still to be decided.
- [**Conclusion: A System You Can See Into**](27-conclusion.html): What the layers add up to, for the student and for the time traveller.
- [**Quick Reference Card: C4 on POSIX**](28-quick-reference.html): C-to-C4 table, the profiles and the tools.
