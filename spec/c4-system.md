# The C4 System Specification: ABI, Runtime, Library, Debugging, Tools

**Status:** first edition, 2026-12-19. This is the companion of the language specification [`c4-v4.md`](c4-v4.md). Section numbers here are written **S0** to **S8**; a bare **§** means a section of the language specification. The narrative book is Volume 2 in [`../book/`](../book/). Where a detail is marked *tbd* the decision stands and the detail is still to be worked out; what is still a question is listed in §18 of the language specification.

---

## S0. Governing Requirements

This document holds only what C4 changes or adds. The language specification's rule applies to the system too: where this document is silent, C and POSIX stand, and the books about them still apply.

1. **The C library done right and the C runtime done right.** libc4, crt0 and c4rt are what C's library and runtime should have been. They are not wrappers around them.
2. **No conflict with C.** A C4 program or library links together with the platform's crt and libc, and with C code that uses them, and nothing collides.
3. **No runtime at all, when asked.** A C4 program compiles and runs with no runtime linked in, as an Ada program can.
4. **Small language, large library.** As in early C, everything that can be a library routine or a runtime routine is one, not a part of the language. A program pays for what it uses: no quaternions used, no quaternion code linked.

### S0.1 The words used

| Term | What it is |
|---|---|
| **language** | What the compiler must understand: syntax, types, layout, checking, code generation |
| **crt0** | Startup code: from the kernel's entry point to the program's `main`, and back out |
| **c4rt** | Helper routines the *compiler* calls on the program's behalf (wide division, decimal rescale, a failed check) |
| **libc4** | Routines the *program* calls on purpose (files, time, text, numbers) |

### S0.2 What stays in the language

A thing belongs in the language only if the compiler cannot check it or generate it from a library declaration.

| In the language | In c4rt or libc4 |
|---|---|
| The five type axes, layouts, views | Text conversion of every type (`fmt`, `scan`) |
| `tunion`, `match`, refinements, linearity | Allocators, including the default `heap` |
| The number lattice and its promotion rules | Decimal, rational and bignum arithmetic beyond what the machine does |
| The algebra construct (shape, product rule, laws; §8.4) | Complex, quaternion, octonion, polynomial, vector, matrix |
| Units (checked, then erased) | Every math function |
| Compile-time evaluation and guaranteed dead-code elimination | The residual `eval` for fexprs, the runtime reflection tree |
| Inline assembly, the ABI, linkage | Task groups, I/O, files, processes, time |
| Operator and other notation (sugar, S0.4) | The function each sugared form calls |
| `atomic` types (single instructions) | Locks, queues, condition variables |

The parameterized algebras of §8.4 are declared **in libc4** with the language's algebra construct. The compiler knows how to apply a product rule and its law flags; it has no built-in knowledge of quaternions. User code may declare new algebras of its own, with operator notation, through the algebra construct only.

### S0.3 Pay only for what you use

- libc4's names are **in scope by default** (a prelude, as Ada's `Standard` is visible). Visibility costs nothing: an unreferenced declaration emits no code, no data and no symbol (§10.1).
- Every function and table is emitted in its own section, so the linker drops the unreferenced ones.
- No routine references another "just in case". `fmt` of an integer must not pull in the float formatter; opening a file must not pull in the allocator; `main` returning must not pull in buffered output.
- The compiler never inserts a call that `c4 explain` cannot name.
- **Test:** for each libc4 module, a program that does not use it has a symbol table without it.

---

### S0.4 Syntax may be sugar over functions

Keeping the work in the library does not mean giving up the notation. A piece of C4 syntax may be **sugar**: another way of writing a call to a function in libc4 or c4rt. `z * w` on two quaternions, a `/` on two decimals, and appending to a growable array are all calls.

- The sugar is defined by the call it stands for, and the specification names that function.
- It is resolved at compile time from the static types. There is no run-time dispatch, and §8.1's ban on ad-hoc overloading stands.
- It costs what the call costs: inlined where the function is small, linked only when used (S0.3).
- `--show-resolved` shows the call, and `c4 explain` shows the routine linked for it.
- In `rt(none)` the rules of S3.1 apply to the function behind the sugar.

*Which function each sugared form names is tbd, form by form.*

---

## S1. Startup (crt0)

```c4
pub define main(args [][]u8, env [][]u8) Status {
    return 0;
}
```

- **Arguments are counted byte strings.** The kernel does not promise UTF-8, so neither does `args`; reading one as text is a checked narrowing (§7.2).
- **`Status`** is a refined `u8`, so an exit status that the system would truncate cannot be written. `exit` has type `never`.
- **Nothing runs before `main`** in C4 code (§14.1). The `.init_array` of linked C libraries is still honoured.
- **Nothing runs after `main`.** There is no `atexit` registry and no implicit flush; a buffered writer is a linear value that the program flushes itself (S4.2).
- **`runtime.auxv`** gives typed access to what C's startup throws away: page size, hardware capability bits, the kernel's random bytes (`AT_RANDOM`), the vDSO.
- Startup does only what the artifact needs: self-relocation for a static position-independent executable, thread-local storage only if thread-local data exists, a stack-protector canary seeded from `AT_RANDOM` only if stack protection is on.

Precedents: nothing runs before `main`, Ada's `Pure` and `Preelaborate` units; `env` beside `args`, Unix's `envp`.

### S1.1 `define start()`: your own entry point (details tbd)

A program may supply the code the machine enters first, in place of crt0.

```c4
define start() {
    asm (x86_64) {
        mov eax, 231;     // exit_group
        xor edi, edi;
        syscall;
    }
}
```

- **It is the entry point**, linked where `_start` would be. It is entered, not called: there is no caller and nothing to return to.
- **The compiler adds nothing.** No prologue or epilogue, no argument marshalling, no pushes or pops, no stack adjustment, no canary, and no sanitizer, profiling or coverage hook. The first instruction written is the first instruction run.
- **The body is `asm` blocks only.** There is no stack frame for C4 statements or locals to live in, so there is no `else` fallback: a target with no matching block is a compile error.
- **Nothing follows the last instruction.** The program must not run off the end.
- **What crt0 did is now the program's job**, wherever it needs it: stack alignment before a call, `args` and `env`, relocation of a position-independent executable, thread-local storage, constructors, exit. On bare metal also the stack pointer, `.data` and `.bss`.
- **Profiles.** `rt(none)`, `rt(c4rt)` and `rt(c4)`. In `rt(c)` C's startup owns the entry point, and `start` is a compile error. A system that accepts system calls only from its libc (S3.2) cannot use raw ones here either.
- *tbd:* how a program that already has an ordinary function named `start` is told apart; whether the compiler rejects a body that can run off its end.

---

## S2. Compiler Support (c4rt)

| Routine group | Linked when |
|---|---|
| Wide multiply and divide | the target lacks the instruction and the program divides at that width |
| Decimal rescale and rounding | a `decimal` is rescaled or divided |
| Software floating point | the target has no FPU and floats are used |
| Block copy and fill | the backend cannot expand a copy inline |
| Stack probes | a frame exceeds the guard page |
| Trap report | a check with the `trap` policy can fail |

### S2.1 The trap

A failed check reports the source place, the predicate's text and the offending value, then stops the program. The handler is replaceable under one documented name. With no handler linked, a trap is a single machine trap instruction, and the source place is recovered from debug information.

**Restarts (decided; details tbd).** Trapping learns from Common Lisp's restarts. There, signalling a fault does not unwind the stack: a handler runs while the failing frame is still live, and chooses among the ways of going on that the code there has offered.

A failed check offers named restarts, such as using another value, retrying, or abandoning the enclosing operation; the handler picks one or lets the program stop. A value supplied to a restart passes the same check, so no restart can carry a bad value forward. With no handler linked, the single trap instruction remains, at no added cost. What is good in Common Lisp's design is what is taken. To settle: how a restart is declared, how handlers are established and nested, whether an unhandled overflow offers any restart, and what is allowed inside a signal or interrupt handler.

Precedents: restarts, Common Lisp; the replaceable handler, GNAT Ada's last-chance handler.

### S2.2 Things with a price

The default `heap` allocator, the reflection tree, task groups and the residual `eval` are each a separate archive member, linked only when referenced:

- **Reflection (§12.1)** stays available by default. The tree is linked only when the program looks a type up at run time; compile-time `intrinsic.typeinfo(T)` never links anything, and a debugger reads DWARF, not the tree.
- **`eval` (§10.3)** is linked only when a dynamic operative survives compilation.
- **`heap`** is linked only when a type names `in heap`.

---

## S3. Runtime Profiles and Coexistence

A profile is chosen per artifact and recorded in `.c4.iface`. The default for a hosted program is `rt(c4)`; on a system that accepts system calls only from its libc (S3.2) it is `rt(c)`.

| Profile | crt0 | c4rt | libc4 | C's crt and libc |
|---|---|---|---|---|
| `rt(none)` | no | no | no | no |
| `rt(c4rt)` | no | yes | no | no |
| `rt(c4)` | C4's | yes | yes | no |
| `rt(c)` | C's | yes | yes | yes |

### S3.1 `rt(none)`: no runtime

The models are GNAT's `No_Run_Time` and zero-footprint runtimes, and Ada's `pragma Restrictions`.

Every construct that would need a routine is, in this profile, one of three things:

1. compiled inline;
2. supplied by the program under a documented name, as GNAT Ada's last-chance handler is;
3. a compile error that names the construct and the routine it would have needed.

Nothing is linked silently. Declarations from libc4 that need no runtime (pure math on machine types, for instance) may still be used, since their code is compiled into the artifact like the program's own.

### S3.2 `rt(c4)`: C4 without a C library

C4's own `_start` and raw system calls. It exists for Linux, whose system-call interface is stable, and for freestanding targets. OpenBSD, macOS and illumos require system calls to go through their libc, so on those systems the hosted profile is `rt(c)`.

| Platform | `rt(none)` | `rt(c4rt)` | `rt(c4)` | `rt(c)` |
|---|---|---|---|---|
| Freestanding | yes | yes | yes, with a supplied system layer | no |
| Linux | yes | yes | yes | yes |
| FreeBSD, NetBSD | yes | yes | tbd | yes |
| OpenBSD, macOS, illumos, Windows | yes | yes | no | yes |

### S3.3 Coexistence rules

- **Own names.** libc4 and c4rt export symbols only in C4's namespace: no `malloc`, `printf`, `errno` or `environ`.
- **One exception, fenced.** A compiler backend may emit calls under the platform's names (`memcpy`, `memset`, `__udivdi3`). When no C runtime is linked, c4rt supplies these as weak symbols from a separate archive. In `rt(c)` that archive is not linked, and the platform's own routines are used.
- **One owner of `_start`.** crt0 defines it only in `rt(c4)`. In `rt(c)` C's startup owns it and calls a plain C `main`, which the C4 compiler emits to build `args` and `env` and call the C4 `main`.
- **No interposing.** In `rt(c)`, libc4 gets memory from libc's allocator and enters the kernel through libc's wrappers, so `LD_PRELOAD`, the sanitizers and replacement allocators keep working.
- **No shared hidden state.** libc4 has no `errno`, no locale and no stdio buffers. A file descriptor shared with C's stdio is the program's to flush.
- **C's obligations are met.** `.init_array`, thread-local storage and `atexit` handlers of C libraries are honoured in every profile that links them.

**Required tests:** a mixed C and C4 program linked under glibc, under musl as a static PIE, and under OpenBSD; an `rt(none)` program whose symbol table holds nothing but its own symbols.

---

## S4. libc4

**libc4 lets a program do everything libc does**, using C4's language facilities (counted strings, `tunion` results, linear values, named allocators) for safety and correctness. Where C's method is already sound it is kept, not reinvented.

### S4.1 Errors

Every call that can fail returns a `tunion` that the caller must `match` (§3.2). There is no `errno`.

Precedents: the algebraic types of ML and Rust.

### S4.2 What the language already supplies

| djb / skalibs | In C4 |
|---|---|
| `stralloc` | `[..]u8 in heap` (§7.1) |
| counted strings | slices (§7.2) |
| `uint16_pack`, `uint32_unpack_big` | `u16 le`, `u32 be` (§2) |
| `alloc` | `in arena(a)` (§7.1) |
| `genalloc`, `strerr_dieN` macro layers | generics (§9.2), slices of strings |

### S4.3 What is taken from djb and skalibs

libc4 is written in C4, from the djb and skalibs designs; it is not a binding to skalibs.


Buffered input and output without stdio; `fmt` and `scan`; TAI time with absolute deadlines; `iopause`; `selfpipe`; execution and spawning without a shell; cdb, with 64-bit offsets; red-black trees (the recommended store for any data that may change; cdb for data that does not) and `genset` (index-based, which suits §7.1); descriptor passing; the kernel random source; `strerr`-style fatal messages; `sysdeps` probing as compile-time facts.

**Sorting** (details tbd). C's `qsort` in the GNU library is already a merge sort and needs no new method. libc4's `sort` keeps that method for keys of varying length, over slices, whose known lengths bound each comparison; its scratch memory is named by the caller (`sort(xs, in arena(a))`), so there is no silent fallback. Keys of fixed size may be sorted in place.

### S4.4 What changes

| Problem in the originals | libc4 rule |
|---|---|
| An error return can be ignored | the result must be matched |
| Unflushed buffer, abandoned temporary file | linear values: flush or commit, or discard; anything else is a compile error |
| Global time stamp and program name | no global state; the clock reading and the name are values |
| Macros standing in for generics | generics |
| Caller sizes `fmt` buffers from constants | the maximum width is a compile-time fact of the type |
| A number scanner that stops or wraps quietly | typed errors (S6.1) |
| 4 GB limit in cdb | 64-bit offsets; the 32-bit format stays readable |
| TAI, UTC and durations are look-alike integers | distinct types |
| Close-on-exec is opt-in | it is the default; inheritance is what is asked for |
| Unkeyed hashing | keyed hashing for tables fed by untrusted input |
| Documentation and tests | a man page for every call, fuzzers on every parser, from the first release |

### S4.5 Files and temporary files

- Every path call is relative to a directory descriptor.
- A temporary file is created **in the target's own directory**. Where the system has `O_TMPFILE` and `linkat`, it has no name until it is complete; elsewhere its name comes from the kernel's random source and it is opened exclusively.
- A temporary file is a linear value. `commit` synchronizes the file, renames it into place and synchronizes the directory. `discard` removes it. A path that does neither does not compile.
- Replacing and not replacing an existing file are different calls (`RENAME_NOREPLACE` where available).
- Scratch files with no target go in `$XDG_RUNTIME_DIR`; other files are placed by the XDG Base Directory rules.
- Network file systems weaken these guarantees; which calls report that is *tbd*.

### S4.6 System interfaces

Only what differs from C is listed. A call not mentioned is the POSIX call with a `tunion` result. Names are tbd.

- **A `Reader` is linear.** `src.close()` closes its descriptor; `src.into_fd()` gives the descriptor back.

- **Descriptors** are a distinct, linear type, not an `int`: closed or passed on exactly once, close-on-exec unless asked otherwise. Reading and writing have whole-buffer forms that finish short transfers and resume after an interruption.
- **Terminals and devices:** changing the terminal mode returns the old mode as a linear value that must be restored. Device requests are typed, one function per request; there is no `ioctl` taking any pointer.
- **Users and privilege:** account lookups return values the caller owns, never static storage. Giving up privilege is one call that sets the supplementary groups, the group and the user in that order, and its failure must be handled. `pledge` and `unveil` are provided where the system supports them, with results that must be matched; elsewhere, using them is a compile error. A program may supply its own fallback with `compt_when` and `defined()`, the unused branch being eliminated.
- **Signals:** handlers are `signal_safe`, checked by the compiler.
- **Programs and jobs:** `spawn` takes a list of arguments and names every descriptor the child inherits. Exit status is a `tunion`: exited, killed or stopped.
- **Pipes and local sockets:** a broken pipe is a returned error. libc4 does not change a signal's disposition by itself. A socket path that does not fit is an error, never truncated.
- **Networking:** ports and addresses are `be` types, so byte order cannot be forgotten. Name lookup returns a list in the caller's arena. Every call that can wait takes a deadline.

Precedents: relative path calls, POSIX `openat`; write and rename, djb and skalibs' `openwritenclose`; the order for giving up privilege, djb's `setuidgid`; `pledge` and `unveil`, OpenBSD; spawning from a list and passing descriptors, skalibs; deadlines, `iopause` and `selfpipe`, djb and skalibs; what a signal handler may do, POSIX's async-signal-safe functions.

### S4.7 The C library, function by function

libc4 and libm cover every main function of C's library. Volume 2 gives the mapping, table by table; its C4 names are working names (details tbd). The same six changes produce nearly every row:

1. a counted slice replaces a pointer with a length or a terminating zero;
2. failure is a `tunion` result, never `errno` or a special value;
3. one generic name serves every type;
4. a precondition is part of the type and is checked where the value enters;
5. nothing returns or keeps static storage;
6. whatever allocates says where.

Wherever a C interface is replaced, the documentation shows the transition: the C code, the C4 code, and what behaves differently.

---

## S5. The Math Library

### S5.1 On by default

The math functions need no import and no link flag. They are declared in libc4's prelude and cost nothing until called (S0.3). Unbounded `bignum` and `rational` results still name their allocator (§8.1).

### S5.2 One name per function

There is no `sinf`, `sinl` or `csin`: one generic name serves every type that the function makes sense for (§9.2).

| Type | Functions |
|---|---|
| Integers, any width, and `bignum` | `gcd`, `lcm`, `isqrt`, `iroot`, `ilog`, `powmod`, the five division roundings (truncate, floor, ceiling, Euclidean, nearest-even), bit counts, widening multiply |
| Rational | `floor`, `ceil`, `round`, `frac`, `rationalize` |
| Decimal | `quantize`, `sqrt`, `exp`, `ln`, `log10`, `pow` |
| Floating point | the C23 set |
| Complex, quaternion | `norm`, `arg`, `conj`, `exp`, `log`, `sqrt`, `pow`, `slerp` |
| Matrix, polynomial | `det`, `solve`, `inverse`, `eval` |

### S5.3 Rules

- **A domain error is a refinement failure** under the Violation Law (§6), not a NaN plus `errno`.
- **Rounding comes from the type** (§8.2). There is no `fesetround` and no floating-point environment.
- **Units:** `sqrt` halves the unit exponents (§8.3); transcendental functions take dimensionless or angle arguments.
- **An irrational function of an exact type** needs an explicit `inexact` target.
- **Accuracy:** `f32` and `f64` results are correctly rounded and therefore identical on every platform, with a named `fast` adjective for looser and faster versions.

Precedents: the prelude, Ada's `Standard`; one generic name per function, Fortran's generic intrinsics; named rounding modes, COBOL; units, F#; exact and inexact, Scheme.

---

## S6. Conversions

### S6.1 To and from text

`fmt` and `scan` exist for every numeric type, for `version`, and for values with units. Together they replace `scanf`, `atoi`, `strtol` and `strtod`. `printf` stays, and is improved.

- No locale.
- Any base from 2 to 36 for integers.
- Floating-point output is the shortest text that reads back as the same value; input is correctly rounded.
- `fmt` writes into a `[..N]byte` whose `N` the compiler computes from the type.
- `scan` returns the value and the count consumed, or a typed error:

```c4
pub tunion Scanned {
    Value(u64, usize);
    Overflow(usize);
    NoDigits;
}
```

  Whether trailing text is an error is the caller's choice: a whole-string form rejects it, a prefix form reports the count.
- A line of output may be a sequence of typed writes, or a `printf` format.
- **`printf` is kept (decided; details tbd).** A format string is a compact language of its own, and a good one ([`c4-v4.md`](c4-v4.md) §11.1). What was wrong with C's was the unchecked types, the variable arguments and the string handling, and those are what C4 repairs: the codes are checked against the arguments at compile time. Its codes may use each type's `fmt` (S6.3). It grows toward Common Lisp's `format` (details tbd).

### S6.2 Between number types

All conversion is `as`, under the Violation Law (§6):

- widening is silent where every value survives;
- narrowing names a policy (`trap`, `clamp`, a fallback, or `try`);
- floating point to integer also names its rounding and what a NaN becomes (C leaves the out-of-range case undefined);
- decimal to and from binary floating point is correctly rounded and crosses the `exact` / `inexact` line explicitly (§8.1);
- a change of unit scale is a rescale with the type's rounding mode (§8.3).

Precedents: `fmt` and `scan`, djb; exact and inexact, Scheme; the checked format string, `printf` with the compile-time checks of Rust and Zig.

### S6.3 `T.scan` and `x.fmt`

Every type that has a text form carries two functions under its own name, whether it is a `u32`, an `f64`, a `struct` or a `tunion`:

```c4
u32.scan(text)         // read one
Point.scan(text)
p.fmt(@out)            // write one: the same call as Point.fmt(p, @out)
```

- **One law.** `T.scan` reads back what `fmt` wrote, and gets an equal value. (A NaN comes back as a NaN.)
- **The text is C4.** `fmt` writes the literal you would write in source, so strings inside it are quoted and escaped. `Writer.put` remains the way to write raw bytes.
- **Format arguments.** `fmt` may take them (details tbd). The one law speaks of `fmt` with none, where base, width and layout come from the type: a `pic`, an adjective, or `as`.
- **Derived from the declaration** at compile time and linked only when used (S0.3). No run-time reflection is involved. The module that declares a type may write its own pair instead, once, under the same law; no other module may.
- **Not every type has one.** Pointers, function pointers, `union` and overlay faces have no derived form; asking for one is a compile error that names the member at fault.
- **Scanning is constructing.** `scan` is available only where a literal of the type could be written, so it cannot forge a value of an opaque type. A refinement is checked and its failure is a returned error, never a trap.
- **Errors are values.** `scan` returns the value and the count consumed, or what went wrong and at which byte. A type that needs storage takes an arena, and nesting depth is bounded (details tbd).
- **A field wins.** C structures have fields called `fmt` (`struct v4l2_format`), so `x.fmt` means the field where there is one, and `T.fmt(x, @out)` always means the function. A variant or enum constant may not be named `fmt` or `scan`.
- **Composite types** such as `([]Point).scan(text)` need a grammar rule; the core grammar accepts only a name before the dot.

`x.f(a)` is a general spelling of `T.f(x, a)` where `x` has no field `f`; `out.put(name)` is one case.

---

## S7. Debugging

- **Ordinary tools work.** `gdb`, `perf`, `addr2line`, `nm` and `LD_PRELOAD` see a C object (§13).
- **Both bodies are described.** Where a function has a C body and a C4 body, DWARF names both as the same function.
- **Trap reports** are as in S2.1, with the same fields whether printed or read by a debugger.
- **`c4 explain`** reports registers, frame, padding, the psABI rule that fired, eliminated regions, fusion, and each runtime routine a function calls with the construct that caused it.
- **The codebase graph** (§12.2) is written by the compiler to an on-disk index; the debugger, the editor and the REPL query it. It is a build product and is never linked into the program.

### S7.1 Teaching the debuggers

The debuggers are taught to read the `.c4` sections and their data, so that a `tunion` prints its variant, a decimal prints its value, a quantity prints its unit and a slice prints its elements (details tbd). C4 ships the support; nothing about it is linked into the running program.

- **GDB** loads scripts that an object names in its `.debug_gdb_scripts` section, or carries inline there. It runs them only from a path the user has marked safe.
- **LLDB**, the LLVM debugger, reads formatters from an `.lldbformatters` section, written in a small bytecode, so no script interpreter is needed for them.
- **adb** and tools like it take no extensions. They see plain symbols and C layouts, and `c4 explain` answers the rest.
- Both kinds of formatter are generated from `.c4.iface` by the compiler, so they cannot disagree with the types. None is written by hand.

Precedents: the codebase graph queries, SLIME's `who-calls` and `who-sets` and Smalltalk's senders and implementors.

---

## S8. The ABI

The linkage rules are §13 of the language specification and are not repeated here. Two additions follow from this document:

- the artifact's runtime profile (S3) is recorded in `.c4.iface`, and linking artifacts with incompatible profiles is a link-time error that names both;
- every libc4 and c4rt entry point follows §13: a plain C symbol, callable from C, with a generated header.

---

## S9. The Build

Borrowed from Zig and Go.

### S9.1 Recompile only what changed

Decided; details tbd. The unit of recompilation is the single function or piece of static storage, not the file or the module, as in Zig's incremental compilation.

- The compiler records, for each declaration, what it depends on: the types, signatures, constants, variables and inlined bodies it used. The record is the complete dependency graph, kept on disk with the codebase graph (§12.2).
- Redefine a `struct`, a `tunion`, a variable or a constant, and everything that depends on it is recompiled, however far along the graph. A change of layout reaches every declaration that used a size or an offset.
- After an edit, only the declarations that changed, and those whose recorded dependencies changed, are compiled again. A new function body with the same signature touches its callers only where they inlined it.
- The linker replaces the changed pieces in the existing output rather than writing it all again.
- The result must behave exactly as a build from nothing does, and a test makes random edits and compares the two.

### S9.2 The rest

Decided; details tbd. Modelled on Zig to begin with, and improved where we can.

- **One command, no build language to learn.** `c4 build` reads the `module` and `import` lines and needs no file at all for an ordinary program, as `go build` does.
- **When a build file is needed it is C4**, run by the compiler, as Zig's `build.zig` is Zig. It declares a graph of steps; independent steps run in parallel.
- **Results are cached by content.** The key is a hash of the source, the imported interfaces, the flags, the target and the compiler. The cache directory can be deleted at any time and is never committed.
- **An unchanged interface stops the rebuild.** `.c4.iface` is already content-addressed (§13): if a change leaves it byte-identical, importers are not recompiled.
- **Analyse only what is referenced**, as Zig does. It is the compile-time twin of S0.3.
- **Test results are cached** as Go caches them: the same test binary reading the same files and environment is not run again.
- **Cross-compiling is the ordinary case**: `c4 build --target=…` needs no second toolchain for `rt(none)`, `rt(c4rt)` or `rt(c4)`.
- **The summary says what was rebuilt and why.**

---

## S10. One Format

Borrowed from Go's `gofmt` and `go fix`. Decided; details tbd.

- **`c4 fmt` has no style options.** There is one layout, so there is nothing to argue about and a diff shows only real changes.
- **It is generated from the grammar.** The HyperBNF grammar that parses C4 also prints it, so a new construct is formatted the day it is parsed.
- **Comments survive.** The core grammar skips them today; it must keep them before `c4 fmt` can exist.
- **Linting is as automatic as formatting**: `c4 build` and `c4 fmt` lint as they go, with nothing to set up, from the same HyperBNF grammar; `c4 fix` applies the findings that have one clear repair (which checks: details tbd).
- **The formatter is checked**: formatting twice gives the same bytes, and the formatted file parses to the same tree. Both run over the whole test corpus.
- **`c4 fix` rewrites code mechanically** when a language or library change needs it, shows the change as a diff on request, and leaves generated files alone.

## S11. Translating C to C4

A translator turns C into C4: each dialect of C has a HyperBNF grammar, and a rewrite-rules version of it emits C4. (Compilation is the other use of the same tool: the C4 grammar is wired to LLVM.) This is what HyperBNF was made for, and its first target is Unix, Seventh Edition.

- **Every C.** It reads all the dialects, from that of 1979 to the current standard, including the old compound assignments (`=+`) and old-style function definitions.
- **The same meaning.** The output means what the input meant on the machine it was written for: the sizes of `int` and `long` and the signedness of `char` become explicit types.
- **The text survives.** Comments stay where they were and the indentation is kept.
- **No guessing.** It does not turn pointers and counts into slices or return codes into results; that is the programmer's next step.
- **Incomplete arrays.** `int a[] = { ... };` translates to `[_]i32` (binding/compound-literal length inference). `extern T x[];`, `T (*p)[]`, and uncounted flexible array members translate to quarantined `[*]T` (§7.1), preserving C's symbol-address and struct-offset ABI without fabricating a slice length. C array parameters (`void f(int a[])`, `void f(int a[10])`) translate to `*i32`, matching C decay. A bare file-scope external tentative definition `char x[];` translates to `[1]i8` with a diagnostic note.
- **The preprocessor.** C4 has none, so macros and conditional compilation must become constants, inline functions and compile-time conditions (details tbd: what becomes of a macro that is none of these).
- **The command** is `c4 translate`.

