<!-- web-nav-top -->
[← Chapter 5 — Syntax Niceties That Pay Rent](05-syntax-niceties.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 7 — Refinements, Storage, Mobility, and Honest Strings →](07-refinements-storage-strings.html)

---
<!-- /web-nav-top -->

# Chapter 6 — Tunion, Match, and Disciplined Early-C Overlays

*Footguns solved: Strict-aliasing UB (Footgun #1), inverted `switch` fall-through (Footgun #8), and overloaded `volatile` for MMIO (Footgun #12).*

## §6.1 — Keeping Early C's Power Without Its Footguns

Before strict aliasing arrived in ANSI C, earliest C (Research Unix V4, V5, and V6) handed systems programmers a remarkable tool: you could lay multiple structured faces directly over the same bytes with zero copies, read shared header fields straight off a buffer pointer, pack tag bits inside an existing control word, or view an IEEE float as a 32-bit integer word.

Earliest C had real footguns: flat global struct-member namespaces (where `0177770->r` worked on an arbitrary integer), silent wrong-face reads when a manual tag drifted out of sync with a `union`, and later C/C++ active-member UB that let optimizers miscompile union punning altogether.

C4 keeps **every ounce of early C's overlay power** and leaves **every footgun** behind.

## §6.2 — Four Aggregate Constructs

C4 carries four aggregate constructs with clean, non-overlapping roles:
1. **`struct` (Product Type + Plan 9 Anonymous Promotion):** Standard C record layout extended with Plan 9's scope-promotion rule for anonymous `struct` and `union` fields. An unnamed `struct Header;` keeps its exact bytes at its exact offset while promoting `version` and `flags` directly into the enclosing struct's scope (`pkt.version`).
2. **`enum` (Tag-Only Sum):** Named integer constants with zero payload overhead.
3. **`tunion` (Tagged Sum + Disciplined Early-C Overlay):** Pronounced *tun-yon*: it rhymes with *onion*. The word is contracted from "tagged union". It covers both high-level algebraic sums and bit-exact wire, disk, and register overlays.
4. **`union` (Quarantined C-ABI Overlap):** Retained strictly for C-ABI interop and untracked external layouts, with **explicitly defined raw-bit reinterpretation semantics** (writing member `a` and reading member `b` is defined bit-level access as in earliest C and C99, never C++-style active-member UB).

```c
// Standard C: named inner field required; manual prefix access
struct Packet {
    struct Header hdr;
    uint8_t *payload;
};
uint8_t v = pkt.hdr.version;
enum Color { RED = 1, GREEN = 2, BLUE = 3 };
```
```c4
// C4: Plan 9 anonymous promotion + quarantined C-ABI union
struct Packet {
    struct Header;        // promotes version, flags into Packet
    payload []u8;
}
let v u8 := pkt.version;
enum Color { Red := 1, Green := 2, Blue := 3 }
```

## §6.3 — Layout-Explicit Tunion Overlays and Shared Headers

For ordinary application types, `tunion` works like an ML or Rust algebraic sum where the compiler chooses tag width and placement:

```c
// Standard C: tag enum + untagged union; no compiler tag check
struct ResultI32 {
    int is_ok;
    union { int32_t ok; uint32_t err; } u;
};
```
```c4
// C4: compiler-managed tagged union (no wrong-face reads)
pub tunion Result(T, E) {
    Ok(T);
    Err(E);
}
```

When you are mapping a wire protocol, an on-disk filesystem block, a NaN-boxed Lisp cell (packing type tags and pointers into the unused payload bits of an IEEE floating-point Not-a-Number value), or a hardware descriptor, adding **`layout`** turns `tunion` into a bit-exact, zero-overhead early-C overlay:

```c
// Standard C: manual header + union + error-prone bit shifts
struct wire_frame {
    struct packet_hdr hdr;
    union { uint16_t ack; struct { uint16_t seq; } data; } u;
};
uint8_t tag = frame->hdr.flags & 0x07;
if (tag == 0) {
    handle_ack(frame->hdr.version, ntohs(frame->u.ack));
}
```
```c4
// C4: bit-exact overlay with Plan 9 header promotion
pub tunion WireFrame layout {
    struct PacketHeader;          // frame.version works directly
    tag at bit 0..2 in flags : u8; // tag in existing bitfield
    Ack  when tag = 0 (u16 be);
    Data when tag = 1 {
        seq  u16 be;
        body []u8;
    };
    Nak  when tag = 3 (u16 be);
}
```

Four rules keep this both as expressive as V6 C and sound:
1. **Explicit bit/byte tag placement and niches:** Put the discriminant at any bit or byte offset (`tag at bit 0..2`, `tag at byte 3`), bind explicit discriminant values (`when tag = 0`), or declare niche encodings (reusing bit patterns a type can never legitimately hold, such as the low zero bits of an aligned pointer, to store the tag for free). The compiler verifies bit widths, alignment, non-overlap, and niche soundness with zero wasted tag bytes.
2. **Shared prefix headers:** Anonymous headers (`struct PacketHeader;`) declared on the `tunion` are readable directly (`frame.version`, `frame.flags`) without matching every variant, while remaining properly scoped and offset-verified (never V6's global flat member namespace).
3. **Tag-checked normal access:** Reading variant-specific fields requires `match`, making accidental wrong-face reads impossible.
4. **Explicit zero-copy cross-face reinterpretation:** When you deliberately want to inspect the raw bits of a float, packet, or `tunion` without copying, you say so with `as`: `val as bit32` copies the bits out, and `@val as @u32 le` is a linear view of them where they lie.

Compare the C99/C++ way of reading an IEEE float's bit pattern (or dispatching a packet header) against C4:

```c
// Standard C / C++: pointer cast violates strict aliasing;
// manual pointer tagging uses raw uintptr_t bit masking!
uint32_t bits;
memcpy(&bits, &val, sizeof(bits));

typedef uintptr_t tagged_ptr_t;
Cell *as_cons(tagged_ptr_t p) {
    return (Cell *)(p & ~(uintptr_t)3); /* tag unchecked! */
}
```
```c4
// C4: the bits of a float (zero UB, compiles to 1 reg move)
let bits bit32 := val as bit32;

// C4: layout-explicit tunion checks the tag at compile time
match frame {
    Ack(seq)           => handle_ack(frame.version, seq),
    Data { seq, body } => handle_data(frame.version, seq, body),
    Nak(seq)           => retry_from(seq)
}

// Desugars to (anonymous header promotion + bit-tag mask):
{
    let _tag u8 := (frame.flags >> 0) & 0x07;
    switch (_tag) {
        case 0: handle_ack(frame.__anon_PacketHeader.version,
                           bswap16(frame.__payload.ack));
        case 1: handle_data(frame.__anon_PacketHeader.version,
                            bswap16(frame.__payload.data.seq),
                            frame.__payload.data.body);
        case 3: retry_from(bswap16(frame.__payload.nak));
    }
}

// Pointer-tag niche: low 2 alignment bits store tag in 8 bytes:
pub tunion TaggedPtr layout {
    tag at bit 0..1 : u2;
    Null  when tag = 0;
    Int   when tag = 1 (i62);
    Cons  when tag = 2 (*Cell align(4));
    Sym   when tag = 3 (*Symbol align(4));
}
// Desugars tag test to `(ptr_bits & 0x3)` and payload to
// `(ptr_bits & ~0x3) as *Cell`.
```

## §6.4 — Linear Views: Dissolving Strict Aliasing and Volatile MMIO

C invented strict aliasing so optimizers could assume a `float*` and an `int*` never pointed to the same memory, then broke decades of real systems code that cast byte buffers to typed headers.

C4 dissolves strict aliasing with **linear lexical views**:

```c
// Standard C: casting raw to uint16_t* is strict-aliasing +
// alignment UB; safe standard C requires copying via memcpy!
uint16_t raw_be;
memcpy(&raw_be, raw, sizeof(raw_be));
uint16_t port = ntohs(raw_be);
use_port(port);
```
```c4
// C4: linear lexical view suspends raw; zero copy, zero UB
let raw [4]u8 := read_wire_bytes();
{
    let port @u16 be := raw[0..1] as @u16 be;
    // `raw` is suspended under its prior view for this block.
    // Compiler proves `port` has exclusive provenance here.
    use_port(port);
}
// When `port` leaves scope, `raw` resumes cleanly.
```

`as` says both things, and the target type says which. `x as T`, with a value type, makes a value: it converts the number where there is a conversion to make, reads the same bits where there is none, and in either case the result is a copy. `x as @T`, with a reference type, is a view: nothing is copied, the two types must be layout-compatible, and the original is suspended for as long as the reference lives.

The view lattice classifies every transition statically: dominating refinements are free, layout-compatible reinterpretations are free and recorded, and bit-incompatible reinterpretations are compile errors. There is no strict-aliasing UB, no `-fno-strict-aliasing` flag, and no `memcpy` ritual just to read a big-endian port number out of a packet.

The same mechanism fixes hardware I/O: **MMIO registers are modeled as pinned views (`mmio`) over fixed physical addresses** with declared width and byte order. Memory access ordering follows the pinning and MMIO rule directly, eliminating C's overloaded `volatile` roulette without dropping into inline assembly:

```c
// Standard C: manual offsets + volatile casts + no byte order
void uart_putc(uintptr_t base, uint8_t ch) {
    volatile uint32_t *status = (volatile uint32_t *)(base + 4);
    volatile uint32_t *data   = (volatile uint32_t *)(base + 0);
    while ((*status & (1u << 5)) != 0) { }
    *data = (uint32_t)ch;
}
```
```c4
// C4: pinned mmio view carries offsets, width, and endianness
pub struct UartRegs {
    data   u32 le mmio;     // offset 0x00: TX/RX FIFO
    status u32 le mmio;     // offset 0x04: bit 5 = TX full
    ctrl   u32 le mmio;     // offset 0x08: enable & divisor
}

pub define uart_putc(base usize, ch u8) {
    let uart @UartRegs pinned := base as @UartRegs mmio;
    while (uart.status & (1 << 5) <> 0) { }
    uart.data := ch as u32;
}
```

## §6.5 — Two-by-Two Dispatch Symmetry: Switch and Match

C4 keeps C's `switch` alongside `match` in a clean 2x2 pairing:

| Construct | Dispatches On | Key Semantics |
|---|---|---|
| **`enum` / `switch`** | Scalars and enums | **Implicit fall-through disabled.** Every arm stops automatically; write explicit `continue` to fall through. |
| **`tunion` / `match`** | Tagged sums, structs, values | Variant, literal, range (`0..9`), nested (`Ok(Some(x))`), struct (`Packet { version: 4, payload, .. }`), guards (`where`), or-patterns (`'a' \| 'e'`), `if match`, `while match`. |

`match` enforces **compile-time exhaustiveness** as a hard error, warns when a wildcard `_` hides newly added named variants, and flags unreachable arms. Adding one variant to a `tunion` immediately surfaces every dispatch site across the codebase that must handle it:

```c
// Standard C: switch falls through; tag unpack manual
switch (op_code) {
    case 0x01:
        log_deprecated();     /* falls through silently! */
    case 0x02:
        exec_read();
        break;                /* forget break -> silent bug! */
    default:
        exec_invalid();
}
if (res.tag == RES_OK && res.u.ok.has_val) {
    return res.u.ok.val;
}
```
```c4
// C-row switch: fall-through off (`continue` opts in)
switch (op_code) {
    case 0x01:
        log_deprecated();
        continue;             // explicit fall-through to 0x02
    case 0x02:
        exec_read();           // stops cleanly without `break`
    default:
        exec_invalid();
}

// C4-row `match`: nested, range, struct, guard, and or-patterns
match tok {
    Digit(d) where d in 0..9   => push_digit(d),
    Char('a' | 'e' | 'i')      => count_vowel(),
    Packet { version: 4, .. }  => handle_v4(tok),
    Ok(Some(val))              => return val,
    Err(code)                  => return fail(code)
}

// Sugar (`if match` and `while match`):
if match Ok(fd) := open(path) { read_all(fd); }
while match Some(t) := next_token(@lex) { emit(t); }

// Desugars to (ordinary exhaustive `match` + `loop`):
match open(path) {
    Ok(fd) => { read_all(fd); },
    _      => { }
}
loop {
    match next_token(@lex) {
        Some(t) => { emit(t); },
        _       => { break; }
    }
}
```

**Where these forms come from.** The overlays are early C's, the anonymous members Plan 9's, and the algebraic sum is that of ML and Rust. For the rest:

| C4 form | Elsewhere | What C4 does with it |
|---|---|---|
| `match` with exhaustiveness and or-patterns | ML and OCaml | a missing variant is a hard error |
| Guards with `where` | Swift writes `where` in a `case` too | guards any arm |
| `if match`, `while match` | Rust's `if let` and `while let` | spelled with `match` |
| No implicit fall-through | Go and Swift, which say `fallthrough`; D says `goto case` | reuses `continue` |
| Bit positions in `layout` | Ada's record representation clauses | the tag and its values are placed too |
| Niche tags | Rust's compiler uses niches too | the programmer can declare them |
| Views that suspend the original | Rust's borrowing does this too | a change of type is what suspends |
| Registers at fixed addresses | Ada places objects at addresses too | a pinned `mmio` view |

Having disciplined raw overlays, Chapter 7 extends the same boundary-checked honesty to refinements, storage brackets, mobility, and strings.

<!-- web-nav-bot -->
---

[← Chapter 5 — Syntax Niceties That Pay Rent](05-syntax-niceties.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 7 — Refinements, Storage, Mobility, and Honest Strings →](07-refinements-storage-strings.html)
<!-- /web-nav-bot -->
