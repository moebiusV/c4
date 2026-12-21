<!-- web-nav-top -->
[← Chapter 9 — Functional Programming Without Hidden Allocation](09-functional.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 11 — The Representation Floor: Cooperative Inline Assembly →](11-inline-asm.html)

---
<!-- /web-nav-top -->

# Chapter 10 — Killing the Preprocessor: DCE, Comptime, and Hybrid Fexprs

*Footgun solved: The scope-blind textual C preprocessor (`cpp`) (Footgun #4).*

C's preprocessor survived fifty years not because anyone loved textual macro expansion, but because it did five concrete jobs that C itself could not do: named constants, conditional compilation, forced inlining, header inclusion, and tiny syntactic abbreviations. Kill `#define` without cleanly replacing all five jobs, and programmers will immediately pipe your language through `m4` or `cpp`.

C4 replaces every one of those five jobs with clean, structural, compiler-checked mechanisms (the fifth, importing declarations, belongs to real modules).

## §10.1 — Guaranteed Dead-Code Elimination

Plan 9 C showed thirty years ago that most `#ifdef DEBUG` blocks do not need a preprocessor at all: an ordinary `if` testing a compile-time constant lets the compiler eliminate the dead branch cleanly. C4 elevates that observation into a **language guarantee**:

Whenever a named `const` governs an `if`, an `and`/`or` short-circuit, or a `match` in syntactic constant context, dead-code elimination is **guaranteed by the specification, even at `-O0`**. "Eliminated" means:
- Zero machine code emitted.
- Zero static data or retained string literals emitted.
- **Zero undefined linker symbol references** from the dead branch.

Ordinary statement-level `if (DEBUG)` **still type-checks both branches**, which stops `DEBUG` and feature-flagged code from silently rotting behind `#ifdef` walls. And because compiled modules carry and hash their constant values, imported constants trigger guaranteed DCE across module boundaries too. `c4 explain` reports every eliminated region:

```c
// Standard C: #ifdef hides dead branch from compiler -> rots!
#define DEBUG 0
void dispatch(struct PacketHeader pkt) {
#if DEBUG
    trace_dump("dispatch", pkt.old_missing_field); /* unparsed */
#endif
    process(pkt);
}
```
```c4
// C4: if (DEBUG) always type-checks, yet emits 0 bytes at -O0
const DEBUG is false;

pub define dispatch(pkt PacketHeader) {
    if (DEBUG) {
        trace_dump("dispatching", pkt.version, pkt.length);
    }
    process(pkt);
}
```

## §10.2 — Parse-Don't-Resolve Conditionals and Modal Notation

Sometimes a dead branch references symbols or struct fields that do not exist on the current target OS or CPU, or lives at declaration scope rather than statement scope. For those cases, C4 provides a uniform **structural `compt_` prefix family**:
- `compt_if` (statement scope)
- `compt_when` (declaration scope)
- `compt_match` (compile-time type dispatch, replacing C11 `_Generic`)
- `compt_for` and `compt_switch`

Every `compt_` construct obeys the **parse-don't-resolve rule**: the unmatched branch is fully parsed (syntax errors are always caught immediately) but skipped during name resolution, emitting an informative note (*"condition not matched, block not checked at line N"*):

```c
// Standard C11: #if for OS dispatch + _Generic type dispatch
#if defined(__linux__)
uint64_t monotonic_ns(void) { return linux_clock_gettime(); }
#else
uint64_t monotonic_ns(void) { return bsd_clock_gettime(); }
#endif

#define pow_typed(base, exp) _Generic((base), \
    int64_t:  c4_powi, \
    uint64_t: c4_powu, \
    double:   c4_powf)(base, exp)
```
```c4
const target is intrinsic.config();

// Declaration-scope conditional: parsed, not name-resolved
compt_when (target.os = .linux) {
    pub define monotonic_ns() u64 {
        return linux_clock_gettime();
    }
} else {
    pub define monotonic_ns() u64 {
        return bsd_clock_gettime();
    }
}

// Compile-time type dispatch (replaces C11 _Generic cleanly)
define pow_typed(base T, exp T) T where T is numeric {
    return compt_match (T) {
        i32 | i64 => c4_powi(base, exp),
        u32 | u64 => c4_powu(base, exp),
        f32 | f64 => c4_powf(base, exp)
    };
}
```

C4 also adopts modal logic notation (from S4 modal logic, where `□` means "necessarily true in all contexts" and `◇` means "possibly true in some context"), with `□` as in Davies and Pfenning's *A Modal Analysis of Staged Computation* and its dual `◇` as in Pfenning and Davies's *A Judgmental Reconstruction of Modal Logic*: **`□`** (U+25A1, closed compile-time evaluation `□(fib 30)`, `□if`, `□when`) paired with its dual **`◇`** (U+25C7, late-bound fexpr/operative, with `◈` and `⟦ ⟧` reserved if multi-stage nesting is ever added). `□`/`◇` are Unicode aliases for the `compt_` spellings.

## §10.3 — Three-Level Inlining Policy

In C, `inline` is a polite suggestion that compilers routinely ignore, forcing systems programmers back to `#define` macros whenever inlining is mandatory for performance or stack discipline. C4 turns inlining into an explicit three-level contract:
- **`inline`:** **mandatory.** If the compiler cannot inline the call (recursion, varargs, address taken), it is a compile error. This makes `inline` functions an honest replacement for function-like macros.
- **`inlinable`:** compiler discretion / hint.
- **`noinline`:** strictly forbidden (essential for stack-frame isolation, profiling, and cold error paths).

```c
// Standard C: `inline` advisory; use macros or GCC attrs
#define CLAMP_U8(x) ((x) > 100 ? 100 : (x)) /* 2x eval bug! */
static inline int hint_fn(int x) { return x + 1; }
__attribute__((noinline)) void cold_log(int err);
```
```c4
// C4: explicit 3-level contract enforced cleanly by spec
pub inline define clamp_u8(x u8) u8 {
    return if x > 100 then 100 else x; // compile error if not
}
inlinable define hint_fn(x i32) i32 { return x + 1; }
noinline  define cold_log(err i32)  { ... }
```

## §10.4 — Special Forms and Hybrid Linkable Fexprs

When we audited the entire Research Unix V7 kernel and userland (plus `pari.h`), roughly 96% of all `#define` macros collapsed cleanly into `const`, `is`, guaranteed-DCE `if`, and mandatory `inline`. The remaining ~3.8% fell into six small, well-understood special-form capabilities:
1. Struct field / member aliases (`b_actf` aliasing `av_forw`).
2. Place-yielding lvalue forms (`gel(x, i) := v`).
3. Conditionally evaluated (call-by-name) arguments, with evaluation mode visible in the signature (for `ASSERT` and `sputc`).
4. Source-text capture via `intrinsic.source(e)` (replacing Reiser `cpp` stringification in assertions).
5. Hygienic-by-default binding with explicit capture declarations when referencing caller locals.
6. Named pattern groups inside `match` (replacing awk's `LEAF`/`UNARY` case-label macros).

For general **operatives / fexprs** (June 2026, drawing on LISP 1.5, John Shutt's Kernel/`$vau`, Nathan Braswell's Kraken online partial evaluator, and Ross Angle's Fexpress binding-time contracts), C4 avoids the false choice between banning dynamic operatives and turning the whole language into a slow interpreter.

Parameter modes form one clean three-point axis: **evaluated `value`**, **`@T` reference**, and **unevaluated `operand<T>`**. Resolvable operatives compile via partial evaluation and binding-time contracts straight down to native machine instructions. Unresolvable dynamic operatives fall into a residual bucket handled by **`eval(term, env_record) -> value`**, where **`eval` is an ordinary library function linked in only when used** (zero bytes in binaries that never need it). Escaping operands carry an explicit first-class `env_record` with known layout (containing only referenced free variables), solving the classic upward-funarg problem (returning an unevaluated expression or closure that still references local variables after the enclosing function's stack frame has exited) with zero dynamic stack peeking:

```c
// Standard C: cpp stringification + unhygienic macro expansion
#define ASSERT_EQ(cond) do { \
    if (!(cond)) panic("failed: " #cond " at " __FILE__); \
} while (0)
#define UNLESS(c, body) do { if (!(c)) { body; } } while (0)
```
```c4
// Special form: conditional argument + source-text capture
operative assert_eq(cond operand<bool>) {
    if (not eval(cond)) {
        panic("failed: ", intrinsic.source(cond),
              " at ", intrinsic.src());
    }
}

// Compile-time resolvable operative (0 `eval` linked!):
operative unless(cond bool, body operand<stmt>) {
    if (not cond) { eval(body); }
}

// Sugar (call sites):
unless (cache.ready) { rebuild_cache(@cache); }
assert_eq(hdr.version = 4);

// Desugars to (partially evaluated at compile time):
if (not cache.ready) { rebuild_cache(@cache); }
if (not (hdr.version = 4)) {
    panic("failed: ", "hdr.version = 4", " at ", "net.c4:42");
}

// Dynamic operative: links `eval` only when invoked at runtime
let thunk := capture(env_record { limit, scale }, body_term);
let res   := eval(thunk.term, thunk.env);
```

## §10.5 — Asking a Type About Itself

C can tell you a few things about a type, each through a different door, and most doors have a strange name on them.

```c
#include <stddef.h>
#define COUNT(a)   (sizeof(a) / sizeof((a)[0]))    /* wrong on a pointer */
#define SWAP(a, b) do { __typeof__(a) t_ = (a); (a) = (b); (b) = t_; } while (0)
size_t where = offsetof(struct packet, length);    /* a macro too */
#define KIND(x)    _Generic((x), int: "int", double: "double", default: "?")
```

`sizeof` is part of the language. `__typeof__` began as one compiler's extension, `offsetof` is a macro, and `_Generic` can only choose among types you listed by hand. None of them can walk the members of a structure.

In C4 `sizeof()` and `typeof()` are functions, and you call them.

```c4
var saved typeof(total) := total;      // a type, written where a type goes
let bytes := sizeof(header);
let t := typeof(header);               // the type itself, to ask about
```

No macro, no underscores.

Beside them stands `defined()`, which says whether a name exists. It is answered while compiling, so in a `compt_when` it chooses code by what is really there, not by guessing from the name of the system.

```c4
compt_when (defined(O_TMPFILE)) {
    define scratch() { open_nameless(); }
} else {
    define scratch() { open_random_name(); }
}
```

**Where these forms come from.** Those not credited above:

| C4 form | Elsewhere | What C4 does with it |
|---|---|---|
| `compt_if` and its family | D's `static if` and Zig's `comptime` | unmatched branches are parsed, not resolved |
| Mandatory `inline` | GCC's `always_inline` does the same | failure to inline is an error |
| Hygienic special forms | Scheme's macros | capture is declared |
| `typeof()` | GNU C's `__typeof__`, now in C23 | a plain name, called like a function |
| `defined()` | the C preprocessor's `defined` | asks the compiler about real declarations |

<!-- web-nav-bot -->
---

[← Chapter 9 — Functional Programming Without Hidden Allocation](09-functional.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 11 — The Representation Floor: Cooperative Inline Assembly →](11-inline-asm.html)
<!-- /web-nav-bot -->
