<!-- web-nav-top -->
[← Chapter 6 — Tunion, Match, and Disciplined Early-C Overlays](06-tunion-overlays.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 8 — The Number Stack: Tower, COBOL PIC, Units, and Algebras →](08-number-stack.html)

---
<!-- /web-nav-top -->

# Chapter 7 — Refinements, Storage, Mobility, and Honest Strings

*Footguns solved: Array-to-pointer decay (Footgun #6), null-terminated string buffer overflows (Footgun #7), and weak `typedef` without invariant enforcement (Footgun #10).*

In C, a percentage is an `int` with a comment reading `/* 0..100 */`. A 16-byte buffer decays into a bare pointer the moment you pass it to a helper function. A string is a `char *` whose length you cannot know without scanning memory until you hit a zero byte or a page fault. Every one of these failures comes from throwing away bounds, capacity, and invariants at function boundaries.

C4 moves all three into the type system, checks them once at the entry boundary, and compiles interior code to straight machine speed.

## §7.1 — Refinement Types: Checked Once, Then Trusted

Any type can carry a pure boolean `where` predicate over `self`, composed with `and`, `or`, `not`, or named pure predicates:

```c4
type Pct   is u8 nowrap where self in 0..100 else clamp;
type Port  is u16 be nowrap where self in 1..65535 else exit;
type Weird is u32 where (even and positive) or sentinel;
```

At every boundary where an unrefined integer enters a refined type, the compiler runs three steps in order:
1. **Prove it statically** (for example, inside a dominating `if (raw in 0..100)` branch) and elide the runtime check.
2. **Disprove it statically** (for example, assigning `150` to a `trap` percentage) and reject it at compile time.
3. **Emit a single boundary check.** Once a value inhabits `Pct`, interior code trusts it and never rechecks it:

```c
// Standard C: range lives in a comment; caller & callee recheck
typedef uint8_t pct_t;        /* 0..100 (unchecked in C!) */
uint8_t clamp_pct(uint8_t raw) { return raw > 100 ? 100 : raw; }
uint64_t apply_discount(uint8_t raw, uint64_t price) {
    if (raw > 100) { return price; } /* manual recheck */
    return price * (100 - raw) / 100;
}
```
```c4
// C4: checked once at boundary (or proved in dominating branch)
pub define apply_discount(raw u8, price u64) u64 {
    if (raw in 0..100) {
        let pct Pct := raw;   // PROVED statically: elided!
        return price * (100 - pct) / 100;
    }
    match (try raw as Pct) {
        Pct(p)        => return price * (100 - p) / 100,
        RangeError(_) => return price
    }
}

// Sugar -> Desugaring for refinement boundary policies:
//   let clamped Pct := raw;       (where Pct has `else clamp`)
let clamped Pct := {
    let _v u8 := raw;
    if (_v > 100) then (100 as unchecked Pct)
    else (_v as unchecked Pct)
};

//   let res := try raw as Pct;      (fallible -> tagged sum)
let res Pct | RangeError := {
    let _v u8 := raw;
    if (0 <= _v <= 100) then Pct(_v as unchecked Pct)
    else RangeError((RangeError){
        .value: _v, .min: 0, .max: 100
    })
};
```

## §7.2 — The Violation Law

Every refinement failure policy obeys one strict rule, **the Violation Law**: a policy must either produce a valid inhabitant of the refined type or diverge (`never`, the bottom type of an expression that never returns, such as `exit` or an infinite loop). An `else ignore` policy is illegal because it would forge an invalid value.

| Policy | Behavior on Out-of-Domain Input |
|---|---|
| `trap` (default in debug) | Deterministic runtime fault |
| `else clamp` | Clamps out-of-range value to nearest valid endpoint |
| `else 100` | Substitutes a verified valid fallback literal |
| `else exit` | Diverges cleanly |
| `else fix(self)` | Calls a repair function returning a valid `T` or `never` |
| `try raw as Pct` | Yields sum type `Pct \| RangeError`, forcing exhaustive `match` |

## §7.3 — One Storage Bracket and Capacity-Derived Mobility

C's postfix `u8 buf[16]` splits the element type from its length and evaporates across function calls. C4 replaces it with one unified prefix bracket `[min..max]T` spanning five storage disciplines:

| Type | Storage Discipline | Derived Mobility |
|---|---|---|
| `[16]u8` | Fixed inline array (`len = cap = 16`) | `pinned` |
| `[..16]u8` | Bounded inline buffer (`0..16`, stack/struct, zero alloc) | `pinned` |
| `[1..16]u8` | Bounded non-empty inline buffer (`1..16`) | `pinned` |
| `[1..]u8` | Growable non-empty (**structural replacement for non-null**: `first()` returns `T`, not optional) | `movable` |
| `[..]u8` | Growable dynamic buffer (may be empty) | `movable` |

**Mobility falls straight out of capacity.** One of C++'s deadliest bugs is taking a pointer into a `std::vector`, pushing one item, triggering a reallocation, and dangling the pointer. C4 catches that bug statically without a full Rust borrow checker:
- Fixed-maxcap containers (`[16]u8`, `[..16]u8`) are **`pinned`** by default: they never reallocate, so interior pointers remain valid across pushes and length changes.
- Unbounded containers (`[..]u8`, `[1..]u8`) are **`movable`** by default: the compiler forbids holding raw interior pointers across mutations (use indices or handles instead).
- Both `pinned` and `movable` can be overridden explicitly (for instance, pinning a heap buffer so overflow fails cleanly instead of reallocating). Linked lists are simply collections of individually allocated `pinned` nodes: dynamic length, stable addresses.

```c
// Standard C: postfix brackets decay; realloc dangles ptrs!
void fill(uint8_t buf[16]);   /* really uint8_t *buf; no len */

uint8_t *vp = &vec.data[0];
vec_push(&vec, 0x42);         /* realloc may move vec.data! */
use(*vp);                     /* silent use-after-free UB! */
```
```c4
// C4: prefix [N]T keeps length; mobility stops dangling ptrs
define fill(buf @[16]u8) { ... }   // buf.len = 16 stays in type

// Pinned bounded buffer: never reallocates -> ptr stays valid
var small [..16]u8 := {};
small.push(0x41);
let p0 @u8 := @small[0];
small.push(0x42);             // OK: `small` is pinned
use(!p0);

// Movable heap buffer: iterator invalidation caught statically!
var vec [..]u8 in heap := {};
vec.push(0x41);
let vp @u8 := @vec[0];
vec.push(0x42);               // ERROR: `vec` is movable!
```

## §7.4 — Named Allocators and Dargent Container Layouts

Dynamic storage always names its allocator right in the type: `in heap`, `in static`, or `in arena(a)`. Nothing hides an allocation behind an ordinary-looking value.

When embedded systems or wire protocols require tight packing of container metadata, **Dargent-style physical layout overrides** let the programmer dictate the exact byte and bit layout of a container:

```c
// Standard C: heap alloc detached from type; manual bit-packing
struct tiny_buf { uint8_t raw[17]; }; /* 4-bit len + data */
static inline size_t tiny_len(const struct tiny_buf *b) {
    return b->raw[0] & 0x0F;
}
```
```c4
// C4: named allocator in type + Dargent bit-packed layout
var dyn_buf [..]u8 in arena(pkt_arena) := {};
type TinyBuf is [..16]u8 layout { len at 0: u4; data at 4 };

// Default `[..16]u8` desugars to a pinned inline struct:
//   struct __b_u8_16 { len u8 where self in 0..16; d [16]u8; }
// With the Dargent override, `buf.len` desugars to
// `(buf.__raw[0] & 0x0F)` and `buf[i]` starts at bit offset 4.
```

The default layout for `[..16]u8` is `{ len: u8, data: [16]u8 }`; the override packs `len` into a 4-bit nibble while keeping the exact same container interface.

## §7.5 — The Honest Four-Rung String Ladder

C4 kills magic `string` types that hide heap allocations or confuse bytes with characters. Character encoding is an adjective just like endianness (`byte utf8`, `byte ascii`, `char(latin1)`), and strings form a transparent four-rung ladder:

1. **`str`** is the literal type `[N]byte utf8 in static` (lives in `rodata`, read-only static program memory, length known at compile time).
2. **`type Text is slice(byte utf8)`** is a zero-copy immutable pointer-plus-length view.
3. **`[..32]byte utf8`** is a bounded inline mutable buffer (literal copies checked for capacity at compile time).
4. **`type String is [..]byte utf8 in heap`** is an owned, growable heap string (`var s String := "boot ok";` allocates transparently because `in heap` sits in the type).

Three finishing touches eliminate routine Unicode errors:
- **`codepoint`** is a 32-bit Unicode scalar value (one character code point, distinct from a raw UTF-8 byte).
- **`len` vs. `cnt`:** `.len` is always the exact **byte** count (`"café".len = 5`); `.cnt` is always the **unit/scalar** count (`"café".cnt = 4`).
- ASCII literals coerce freely to UTF-8; narrowing UTF-8 back to ASCII is a checked coercion obeying the Violation Law. String escapes follow JavaScript's clean set (`\n \t \r \\ \" \0 \xHH \uHHHH \u{1..6 hex}`).

```c
// Standard C: bare char * conflates literal, slice, buf & heap
const char *lit = "caf\xC3\xA9"; /* strlen=5; no scalar cnt */
char scratch[32];
snprintf(scratch, sizeof(scratch), "boot ok");
char *owned = strdup("ready");   /* hidden malloc, must free */
```
```c4
// C4: four explicit rungs + .len (bytes) vs .cnt (scalars)
let lit     str             := "caf\u{00E9}"; // [5]byte static
let view    Text            := lit;           // ptr+len slice
var scratch [..32]byte utf8 := "boot ok";     // comptime check
var owned   String          := "ready";       // heap allocated
// lit.len = 5 (bytes), lit.cnt = 4 (Unicode scalars)
```

<!-- web-nav-bot -->
---

[← Chapter 6 — Tunion, Match, and Disciplined Early-C Overlays](06-tunion-overlays.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 8 — The Number Stack: Tower, COBOL PIC, Units, and Algebras →](08-number-stack.html)
<!-- /web-nav-bot -->
