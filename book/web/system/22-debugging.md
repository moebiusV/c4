<!-- web-nav-top -->
[← Chapter 24 — Inspecting a Binary](21-inspecting.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 26 — Building →](23-build.html)

---
<!-- /web-nav-top -->

# Chapter 25 — Debugging

**Either preventable, or debuggable.**

*The problem: the program stops, and tells you almost nothing.*

To **debug** is to find out why a program did what it did. C4's rule is **debuggable, not preventive**: the language lets you do the direct thing, and then makes sure you can find out what happened.

**From 1979:** you had `adb` and a core file (the image of memory written when a program died). Both still exist. What you did not have is a compiler that keeps its notes.

## §25.1 — Ordinary Tools Work

A C4 binary is an ordinary binary with extra sections, so the tools that exist today work on it: `gdb`, the usual debugger, which stops a program at a chosen line and lets you look around; `perf`, which measures where the time goes; `strace`, which prints every request the program makes of the kernel. Debuggers rely on **DWARF**, records the compiler stores beside the code saying which instruction came from which line and where each variable lives. Where C4 compiles a function twice, once for C callers and once for faster C4 callers, DWARF names both as one function, so a breakpoint on it stops in whichever ran.

## §25.2 — The Check That Vanishes

Before looking for a bug we must be sure the program is the one we wrote. Debugging is hardest when the program you read is not the program that runs. C allows this, and every C programmer should see it once.

```c
#include <limits.h>
int will_overflow(int a)
{
    return a + 100 < a;     /* meant: did the sum wrap? */
}
```

Signed overflow is **undefined behavior**, so an optimizing compiler may assume it never happens, conclude that `a + 100 < a` is always false, and delete the test. The program works in the debugger, built without optimization, and fails in the field.

```c4
define will_overflow(a i32) bool {
    return a + 100 < a;     // wraps, and the test is real
}
```

In C4 integer arithmetic wraps unless the type says otherwise, so the test means what it says. Where overflow is a mistake, say that too, and be told when it happens:

```c4
let total u32 trap := price * count;   // stops, naming both
```

## §25.3 — A Failed Check Says What Failed

A C program that follows a bad pointer prints `Segmentation fault` and nothing else. C4's checks come from its types, and a failed one reports the place, the rule and the value:

```c
/* Standard C: by the time anything fails, the bad value is gone */
uint16_t port = parse(buf);      /* 0 slips through */
assert(port != 0);               /* "Assertion failed" */
```
```c4
// C4: the rule is part of the type
type Port is u16 be where self in 1..65535;
```
```text
trap: server.c4:41 in handle
  check:  self in 1..65535
  value:  0
  type:   Port
```

A **trap** is a deliberate, immediate stop. The routine that prints this report belongs to c4rt and you may replace it. A program without one stops on a single trap instruction, and the debugger recovers the same three facts from DWARF.

## §25.4 — Finding a Bad Index

The commonest failure of all has no rule written down anywhere in C.

```c
#define N 16
int table[N];
void record(int slot, int value)
{
    table[slot] = value;     /* slot 16: writes past the end */
}
```

C writes the value wherever that happens to be. The damage shows later, in an unrelated variable. Tools exist: **AddressSanitizer**, a compiler option that surrounds arrays with trip wires, finds it, at about half the speed and much more memory, and only if you turned it on for that run.

```c4
var table [16]i32 := 0;

define record(slot usize, value i32) {
    table[slot] := value;    // slot is checked against 16
}
```

The array's length is part of its type, so the check needs no extra tool. Where the compiler can prove the index is in range, the check costs nothing because it is not there. Where it cannot, it is one comparison, and `c4 explain` lists it.

## §25.5 — Teaching the Debugger Your Types

A debugger knows C. Show it a decimal and it prints a whole number; show it a tagged union and it prints the tag and every variant at once, most of them nonsense.

```
(gdb) print price              (with no help)
$1 = 1250
(gdb) print price              (taught)
$1 = 12.50 USD
```

The compiler already records every type in the `.c4.iface` section of the object. From that record it writes **formatters**, small programs the debugger runs to print a value: the variant of a `tunion`, the places of a decimal, the unit of a quantity, the elements of a slice. Nobody writes them by hand, so they cannot fall behind the types.

Each debugger takes them its own way. **GDB** looks in a section named `.debug_gdb_scripts`, and runs what it finds only from a directory you have marked safe, because opening a program should not run its author's code. **LLDB**, the debugger of the LLVM project, reads an `.lldbformatters` section written in a tiny bytecode. **adb** and its relatives take no lessons: they show C layouts and plain symbols, and `c4 explain` tells you the rest.

None of this is linked into the running program.

## §25.6 — The Program's Own Map

The compiler also saves a **call graph** (which function calls which) and a record of who reads and writes each shared variable. Questions that cost an afternoon with `grep` become one command: who can reach `flush_log`, who changes `config`, can this signal handler end up allocating memory. The full list is in Volume 1, Chapter 12. The index lives on disk beside your build. It is never part of the program, so asking questions costs the program nothing.

## §25.7 — When There Is No Runtime

A program built with no runtime (Chapter 23) is debugged the same way: trap instructions, DWARF and the map. Only the printed report disappears, unless the program supplies its own handler. GNAT, the GNU Ada compiler, calls that a **last-chance handler**, and it is a good name.

**Where these come from.**

| Here | The precedent |
|---|---|
| asking who calls, reads or changes something | SLIME's `who-calls` and `who-sets`, and Smalltalk's senders and implementors |
| integer arithmetic that wraps unless the type says otherwise | the machine; Java and Go wrap too |
| formatters shipped for the debugger | a parallel: Rust ships them for GDB and LLDB |
| the last-chance handler | GNAT Ada |

<!-- web-nav-bot -->
---

[← Chapter 24 — Inspecting a Binary](21-inspecting.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 26 — Building →](23-build.html)
<!-- /web-nav-bot -->
