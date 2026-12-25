# Using C4 on a POSIX System

*Where C gets in your way, C4 makes a way.*

Read online chapter by chapter below, or download the typeset [**PDF**](../../using-c4-on-a-posix-system.pdf) or single-file [**HTML**](../../using-c4-on-a-posix-system.html). Back to [C4 Home](../../../).

## Chapters

- [**The Two Volumes**](contents.html): The chapters of both volumes.
- [**Introduction: The Other Half of the System**](00-intro.html): Who this volume is for, the four promises, and the three names crt0, c4rt and libc4.
- [**Chapter 2 — libc4: Errors and Buffers**](01-errors-buffers.html): Results in place of errno, buffered output without stdio, and values you must finish.
- [**Chapter 3 — Text In and Out: fmt and scan**](02-fmt-scan.html): Scanning that reports overflow, formatting that knows its width, and no locale or format strings.
- [**Chapter 4 — Strings, Memory and Characters**](02a-strings-memory.html): string.h, ctype.h and malloc, with lengths that are known.
- [**Chapter 5 — Descriptors**](03-descriptors.html): A file descriptor that cannot be closed twice, leaked or read short by accident.
- [**Chapter 6 — Files and Temporary Files**](04-files.html): Saving a file so that it survives, temporary files that cannot leak, and directories held open.
- [**Chapter 7 — Terminals and Devices**](05-terminals.html): A terminal mode you cannot forget to restore, and device requests with types.
- [**Chapter 8 — Users and Privilege**](06-users.html): Account lookups you own, and giving up privilege in one call that cannot be ignored.
- [**Chapter 9 — Time and Waiting**](07-time.html): Time that does not repeat, deadlines, and waiting for many things.
- [**Chapter 10 — Signals**](08-signals.html): What a handler may do, checked by the compiler.
- [**Chapter 11 — Running Programs and Jobs**](09-programs-jobs.html): Starting programs without a shell, and endings you cannot misread.
- [**Chapter 12 — Talking Between Processes**](10-ipc.html): Broken pipes as errors, socket paths that are never cut short, and passing descriptors.
- [**Chapter 13 — The Network**](11-network.html): Byte order held by the type, name lookup you own, and deadlines on every call.
- [**Chapter 14 — Constant Databases, Trees and Random Numbers**](12-cdb-trees-random.html): The constant database, index-based trees, keyed hashing and random numbers.
- [**Chapter 15 — The Rest of C's Library**](12a-c-rest.html): stdint, limits, assert, setjmp, stdarg: what replaces them.
- [**Chapter 16 — The Math Library**](13-math.html): Math with no flags, one name per function for every kind of number, and algebras in the library.
- [**Chapter 17 — Converting Between Numbers**](14-conversions.html): Conversions with named policies and no undefined cases.
- [**Chapter 18 — Porting a C Program**](14a-porting.html): Translating C of any age into C4, then tightening it one file at a time.
- [**Chapter 1 — How Source Code Becomes a Running Program**](14b-linking.html): How does source code become a program that runs? Assembly, object files, libraries, the ABI, a.out to ELF, DWARF and the loader.
- [**Chapter 19 — Binary Formats, Dynamic Linking, and Memory Protection**](14c-formats-linking.html)
- [**Chapter 20 — The ABI: The Interface Travels With the Binary**](15-abi.html): C linkage by default, interface sections that travel with the binary, the two hashes, dual bodies and versioning.
- [**Chapter 21 — What C's Runtime and Library Do Today**](17-c-today.html): C's startup, hidden helper calls and library habits, and why they cannot simply be left out.
- [**Chapter 22 — Startup: crt0**](18-startup.html): main with counted arguments, nothing before or after it, and only the startup steps a program needs.
- [**Chapter 23 — c4rt: What the Compiler Calls**](19-c4rt.html): The compiler's helper routines, the services with a price, notation as sugar over calls, and the trap handler.
- [**Chapter 24 — Runtime Profiles: From Nothing to Living With C**](20-profiles.html): No runtime, C4's own, or C's: four profiles and the rules that keep C4 and C from colliding.
- [**Chapter 25 — Inspecting a Binary**](21-inspecting.html): c4 explain, why each routine was linked, differences between releases, and generated C headers.
- [**Chapter 26 — Debugging**](22-debugging.html): Either preventable, or debuggable.
- [**Chapter 27 — Building**](23-build.html): What make cannot see, one build command, and results remembered by their content.
- [**Chapter 28 — One Format**](24-format.html): One layout with no settings, printed from the grammar, and mechanical fixes.
- [**Chapter 29 — Lineage: djb, skalibs, and What Changed**](25-lineage.html): What Bernstein wrote, what skalibs added, and what libc4 changes.
- [**Conclusion: A System You Can See Into**](27-conclusion.html): What the layers add up to, for the student and for the time traveller.
- [**Quick Reference Card: C4 on POSIX**](28-quick-reference.html): C-to-C4 table, the profiles and the tools.
