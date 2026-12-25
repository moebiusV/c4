<!-- web-nav-top -->
[← Chapter 13 — The Grammar Is the Standard](10b-grammar.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Afterword: From Chronicle to Compiler →](13-afterword.html)

---
<!-- /web-nav-top -->

# Chapter 14 — Modules, Concurrency, and Whole-Program Debuggability

*Footguns solved: Textual `#include` and header guards (Footgun #4), overloaded `volatile` and fragile reentrancy (Footgun #12), and spooky action at a distance.*

A systems language does not live inside one source file. Real programs span dozens of modules, link against Fortran/LAPACK and C libraries, run across multiple cores and signal handlers, and get debugged at two in the morning when an unexpected write corrupts shared state. This chapter ties together C4's module system, its whole-program optimization signatures, its concurrency axis, and its compiler-persisted debuggability.

## §14.1 — Modules Beside Headers

A header is pasted into every file that includes it, and each file compiles the text again. A macro defined before the `#include` can change what the header means, so the same header may describe two different things in one program.

```c
/* stack.h */
#ifndef STACK_H
#define STACK_H
#include <stddef.h>
struct stack { int item[64]; size_t depth; };
int  push(struct stack *s, int v);
int  pop(struct stack *s, int *out);
#endif
```

```c4
module stack;

pub opaque struct Stack {
    item  [64]i32;
    depth usize;
}

pub define push(s @Stack, v i32) bool {
    if (s.depth = 64) { return false; }
    s.item[s.depth] := v;
    s.depth += 1;
    return true;
}
```

The C program may change `depth` behind the library's back, because C makes it choose between showing the fields and forbidding local variables of the type. The C4 module is compiled once; `opaque` exports the size, so a caller can declare a `Stack`, and hides the fields.

## §14.2 — A C-Like Module System Without Header Guards

C4 replaces `#include`, header guards, and repeated header parsing with a clean **C-like module system** synthesizing the proven ideas of Modula-2, Ada, and SML (originally prototyped in our February 2026 newLISP module paper and refined in September 2026):

```c
// Standard C: textual #include + header guards + pointer-only
// opaque structs (forces heap alloc!); #define param macros
#ifndef HT_H
#define HT_H
#include "buf.h"
struct inode;                 /* callers cannot stack-alloc! */
#define DIRSIZ 255
#include "dir.h"
#endif
```
```c4
// C4: clean binary-indexed modules; Ada opaque exports size!
module ht : bdev;             // module + SML structural check
import buf;                   // static dependency -> buf.xxx
import tty is dev.tty;        // alias + dotted hierarchy
use buf { struct buf, B_READ, B_ERROR }; // explicit list only
const NBUF is param.NBUF;     // renaming via is

pub struct buf { ... };       // transparent: layout + fields
pub opaque struct inode { ... }; // stack-alloc OK; fields hid
pub struct file;              // incomplete: pointer-only

module dir(const DIRSIZ is 14);      // parameterized module
import bigdir is dir(DIRSIZ is 255); // deduplicated instance
```

Five discipline rules keep builds fast and predictable:
1. **Private by default, `pub` opt-out:** Mapped 1:1 to ELF `LOCAL` vs. `GLOBAL` symbol visibility.
2. **Three-level Ada opacity:** `pub struct` exports fields and layout; `pub opaque struct` exports size and alignment (so callers can stack-allocate and pass by value!) while hiding internal fields; `pub struct name;` is pointer-only.
3. **Two-phase cycle rule (Modula-2):** Cycles between module *implementations* are legal (Phase 1 extracts interfaces from declarations alone; Phase 2 compiles bodies); cycles between *interfaces* (such as cyclic struct sizes) are fatal.
4. **No hidden module initialization (`Pure`/`Preelaborate`):** File-scope initializers must be constant or link-time expressions, eliminating C++'s static initialization order fiasco.
5. **Headerless binary import and LSP (Language Server Protocol, powering IDE autocomplete and go-to-definition) single-pass guarantee:** A binary that comes without headers is imported by its path and extension, as in `import "path/lib.a"` (with explicit link-name clauses on `pub` for V7 8-character `a.out` symbols or Fortran trailing underscores). Module-level `compt_if` branches must export identical interfaces, guaranteeing single-pass name resolution for language servers.

## §14.3 — LAPACK, Fortran, and Ada Optimization Signatures

Fortran, COBOL, Ada, and Dennis Ritchie's PDP-11 compiler each beat modern C on specific workloads because their signatures communicate aliasing, purity, and stride facts that C's pointer model threw away. C4 exposes every one of those contracts directly in the signature and persists them inside `.c4.iface`, giving **whole-program optimization across `.a` archives without LTO (Link-Time Optimization, re-optimizing all object files together during linking)**:

- **Stride distinct from extent (`LDA`, Fortran/LAPACK's Leading Dimension of Array: the row-to-row step in memory):** Shaped arrays and matrices separate logical extent from memory stride, making submatrix views and cache tiling first-class while matching Fortran 2018's `CFI_cdesc_t` descriptor directly for zero-overhead LAPACK calls.
- **LAPACK storage formats on the layout axis:** `full`, `packed`, `band`, `tridiagonal`, and `UPLO` live in the type.
- **Same-type parameter disjointness:** Checkable at call boundaries (unlike C's unchecked `restrict` UB trap).
- **Parameter modes (`in`, `out`, `inout`):** Avoid raw pointers for out-parameters, clarify data flow for the optimizer, and prepare cleanly for a future SPARK/Why3 proof layer.
- **Compiler-verified `pure`, `Global => null`, and `Nonblocking`:** Checked against the function body, licensing CSE (Common Subexpression Elimination, computing a repeated pure expression once and reusing it), loop hoisting, and reordering safely.
- **Cross-module `aliased`:** Following Ada, taking `@x` on a local requires declaring it `aliased`, giving every non-escaping local free register promotion and SROA (Scalar Replacement of Aggregates, splitting a local struct's fields directly into CPU registers).
- **Fixed-trip-count loops, Ada RM 11.6 check-reordering permission, and address representation clauses.**

```c
// Standard C: unchecked `restrict` UB; missing LDA/purity ABI;
// taking &x implicitly prevents register promotion
void dgemm_kernel(int m, int n, int k, double alpha,
                  const double * restrict a, int lda,
                  const double * restrict b, int ldb,
                  double beta, double * restrict c, int ldc);
int x = 1; maybe_store(&x);   /* can &x escape? must reload! */
```
```c4
// C4: stride (LDA), verified `pure`, disjointness in .c4.iface
pub pure define dgemm_kernel(
    in    alpha f64,
    in    a     matrix[m, k](f64) col_major stride(lda),
    in    b     matrix[k, n](f64) col_major stride(ldb),
    in    beta  f64,
    inout c     matrix[m, n](f64) col_major stride(ldc)
) where disjoint(a, b, c) {
    ...
}

var x aliased i32 := 1;       // Ada rule: @x requires `aliased`
var reg_only  i32 := 2;       // non-escaping -> free register
```

## §14.4 — The Race, in Both Languages

Two processors that add to one variable at the same time can lose a count. Each reads the old value, each adds one, each writes. Two additions happened and the variable rose by one. This is a **data race**.

```c
/* Standard C: compiles cleanly, and is wrong */
static long hits;
void serve(void) { hits = hits + 1; }

/* C11: right, if every user remembers */
#include <stdatomic.h>
static atomic_long good_hits;
void serve_well(void) { atomic_fetch_add(&good_hits, 1); }
```

In C4 the sharing is part of the variable's type, so it cannot be forgotten at one of the places that use it:

```c4
var hits atomic u64 relaxed := 0;

define serve() {
    hits += 1;       // one indivisible add
}
```

**From 1979:** with one processor you protected a variable by raising the processor priority with `spl7()`, so that no interrupt could arrive. That does not stop a second processor, and there now is one, and usually many more.

## §14.5 — Reentrancy, Threading, and the Fifth Type Axis

C waited thirty-eight years for a memory model, leaving `errno`, `strtok`, `fork`+threads, and `volatile` as permanent reentrancy hazards. C4 addresses SMP (Symmetric Multiprocessing, multi-core shared-memory CPUs) concurrency cleanly from day one via **Axis 5 (`sync` / sharedness)**:
1. **`local` (default, thread-private), `shared` (requires synchronization), `atomic`, and `mmio`** sit explicitly on the type.
2. **Memory ordering lives in the type:** `atomic u32 relaxed`, `atomic u32 acquire`, `atomic u32 release`, `atomic u64 seq_cst` (C11/C++11 memory model built in).
3. **`Send` and `Share`** auto-derived markers track what may safely move or alias across threads.
4. **Cross-thread view exclusivity** extends the linear view suspension of Chapter 6 across threads.
5. **Context-safety attributes and reentrancy-by-declaration:** Functions are reentrant by default unless their signature declares shared state; `signal_safe`, `interrupt_safe`, and `fork_safe` document and verify low-level handler safety.
6. **Structured concurrency:** Scoped task groups require an explicit detach to outlive their lexical scope.

```c
// Standard C11: orderings repeated per call; safety in doc
#include <stdatomic.h>
struct ring_u64 {
    _Atomic size_t head, tail;
    uint64_t buf[1024];
};
/* Must remember explicit acquire/release on EVERY access! */
bool ring_try_push(struct ring_u64 *r, uint64_t v) {
    size_t t = atomic_load_explicit(&r->tail,
                                    memory_order_relaxed);
    size_t next = (t + 1) & 1023;
    if (next == atomic_load_explicit(&r->head,
                                     memory_order_acquire))
        return false;
    r->buf[t] = v;
    atomic_store_explicit(&r->tail, next, memory_order_release);
    return true;
}
```
```c4
// C4: memory orderings & handler safety live right on the types
pub struct Ring(T, const N is usize) where T is Send {
    head atomic usize acquire;
    tail atomic usize release;
    buf  [N]T;
}

pub signal_safe define ring_try_push(
    r @shared Ring(u64, 1024), v u64
) bool {
    let t usize := r.tail;
    let next usize := (t + 1) & 1023;
    if (next = r.head) { return false; }   // acquire load
    r.buf[t] := v;
    r.tail   := next;                      // release store
    return true;
}
```

## §14.6 — Reflection and Compiler-Persisted Codebase Graph Queries

Finally, C4 delivers on both halves of transparency: runtime reflection and whole-codebase debuggability.

- **Per-type reflection (`intrinsic.typeinfo(T)`):** Zero-cost compile-time struct exposing name, width, layout, field offsets, byte order, predicates, and mobility. At runtime, a static per-type red-black tree (a self-balancing lookup table) is available by default and linked only when the program looks a type up (its cost scales with distinct *types*, never per instance; opt out via `-fno-reflect` or per-module `noreflect`), alongside opt-in vtable (virtual method table, a table of function pointers for runtime dynamic dispatch) erasure (`let a dyn := erase(port);`).
- **Compiler-persisted codebase graph queries (Principle 6: *Debuggable, Not Preventive*):** Instead of throwing away its call graph and data-flow graph after codegen, the compiler maintains an incremental on-disk index queryable from the IDE, debugger, REPL, and compile-time reflection:
  - `intrinsic.callers(fn)` and `intrinsic.callees(fn)` for transitive call edges.
  - `intrinsic.readers(global)` and `intrinsic.writers(global)` for every access to ambient state anywhere in the program.
  - `intrinsic.effects(fn)` for the full transitive effect closure (I/O, allocation, syscalls, shared-state writes).
  - **Warn-not-forbid annotations** that surface ambient dependencies at call sites without rejecting compilation.

```c
// Standard C: manual field tables, vtable structs, grep
struct field_desc { const char *name; size_t off; };
static const struct field_desc pkt_fields[] = { ... };
/* Finding every global writer needs grep across .a libs! */
```
```c4
// C4: reflection, opt-in erasure, & compiler graph index
let ti   := intrinsic.typeinfo(PacketHeader);
let a dyn := erase(port);
let ws   := intrinsic.writers(global_clock_offset);
```
```text
$ c4 graph writers global_clock_offset
  src/ntp.c4:142    ntp_slew_step()   [direct, shared atomic]
  src/boot.c4:38    init_timebase()   [direct, boot-only]

$ c4 graph effects parse_packet
  alloc:   arena(pkt_arena)
  globals: read(packet_stats)
  syscalls: none
  signal_safe: true
```

You keep full authority over the machine, and you can trace every incoming edge of the graph in one query.

**Where these come from.** The module system names its sources above: Modula-2, Ada, SML and the newLISP paper. For the rest:

| C4 choice | Elsewhere |
|---|---|
| Parameterized modules | Ada's generic packages |
| Types carried inside the binary | Java class files and .NET assemblies carry them too |
| `in`, `out`, `inout` | Ada's parameter modes |
| `pure`, `Global => null`, `Nonblocking` | Ada and SPARK |
| `LDA` and array descriptors | Fortran, LAPACK and Fortran 2018's `CFI_cdesc_t` |
| Memory orders | C11 and C++11 |
| `Send` and `Share` | Rust's `Send` and `Sync` |
| `signal_safe` | POSIX's async-signal-safe functions |
| Scoped task groups | an Ada block waits for its tasks too |
| Graph queries | SLIME's `who-calls`, Smalltalk's senders and implementors |

That finishes the tour of the language itself; the Afterword steps back to count the bug classes abolished by construction and lay out the engineering tracks.

<!-- web-nav-bot -->
---

[← Chapter 13 — The Grammar Is the Standard](10b-grammar.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Afterword: From Chronicle to Compiler →](13-afterword.html)
<!-- /web-nav-bot -->
