<!-- web-nav-top -->
[← Chapter 2 — The Founding Principles](02-principles.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 4 — The Crown Jewel: The Operator Precedence Ladder →](04-precedence.html)

---
<!-- /web-nav-top -->

# Chapter 3 — Representation in the Type: The Five Axes

*Footguns solved: Weaponized integer overflow (Footgun #1), silent integer promotion traps (Footgun #9), and weak `typedef` aliases (Footgun #10).*

When you parse a network header or program a disk controller in C, five real facts describe a single 16-bit field: it is 16 bits wide, unsigned, big-endian on the wire (most significant byte stored first, the reverse of x86's little-endian order), aligned to 2 bytes, and must not silently wrap past 65,535. C lets you write `uint16_t` and forces you to hide the remaining four facts in comments and scattered `ntohs()` calls. Miss one `ntohs()` and the code compiles cleanly and corrupts live traffic on every little-endian host.

Why did C leave four of those five facts out of the type, and what else is a type system supposed to say? Answering that clears the ground for C4's five orthogonal axes.

## §3.1 — What a Type Is For

A static **type system** (the rules by which a compiler classifies every value and expression before the program runs, rather than attaching runtime tags as Python or JavaScript do) can do two different jobs. It can describe *representation*: how many bits a value takes, where they sit, and which machine instructions apply to them. Or it can state *logic*: facts proved before execution—what values are valid (a port is never zero; a switch handles every packet kind; meters are not added to seconds) and how storage may be accessed (who may alias or mutate it). The two jobs grew up separately, and C was born to do the first.

Two further labels are often tangled together and are worth keeping apart. *Static* versus *dynamic* asks **when** types are checked (at compile time or while the program runs); *strong* versus *weak* asks **how strictly** they are enforced—whether the language refuses to mix unrelated types or quietly coerces and reinterprets them. The two choices are independent: Python is dynamic and strong (`"3" + 4` fails rather than guessing), JavaScript is dynamic and weak, and C is static yet famously weak (quietly turning `-1` into a huge unsigned integer, letting `typedef`s interchange, and allowing unchecked casts).

C's types came from need. Its parents BCPL and B had one type, the machine word. The PDP-11 broke that: it had bytes as well as words, and floating point was on its way, so the compiler had to be told which was which. `char`, `int`, `float`, pointers and structures arrived between 1971 and 1973 to tell it. A C type answered two questions, how big and which instruction, and checked very little. In Sixth Edition C a member name was an offset that could be applied to any pointer or integer, integers and pointers were assigned to each other freely, and no call was checked against the function it called (a job later left to a separate program, `lint`, in Seventh Edition). The types described the machine and trusted the programmer.

The other kind of type was arriving just as that C was being fixed in print. In December 1978, the year of Kernighan and Ritchie's book and weeks before Seventh Edition Unix, Robin Milner published the type discipline of ML, the command language of the Edinburgh LCF theorem prover, proving that well-typed programs could not "go wrong". It is now called **Hindley-Milner** (the logician Roger Hindley had found the central result for combinatory logic in 1969, and Luis Damas and Milner proved the algorithm complete in 1982). The compiler *infers* (works out for itself) the most general type of every expression with no declarations written, and one function, such as the length of a list, is checked once and works at every element type: **parametric polymorphism**. Joined in the 1980s by **algebraic data types** (records and tagged sums—values that are one of several named cases, taken apart by pattern matching), it became the foundation of Standard ML and Haskell, and its influence reaches into Rust and Swift. C's designers did not have Hindley-Milner to use: in 1979 it was known to few people outside theorem proving and type theory. And it carried a price that a systems programmer notices. To let one compiled function serve every type, the classic Hindley-Milner implementations—Standard ML, OCaml, and Haskell—gave every value the same uniform shape, a single machine word, often a pointer to a boxed value on a garbage-collected heap. Hindley-Milner types say a great deal about what a program means and nothing about where its bits are.

A third line checked logic directly on machine values, with no heap or garbage collector required. ALGOL 68 had tagged unions; Pascal had subranges and strong typing; CLU had parameterized types bounded by `where` clauses; and Ada (designed in the late 1970s and standardized in 1983) combined range types, distinct derived types, checked overflow, and specialized direct generics while putting physical bit layout in separate representation clauses. Those languages showed that logical checking did not require a garbage collector, but they stood outside Unix and lacked C's direct, lightweight grip on memory and overlays, so systems programmers stayed with C.

C, meanwhile, went its own way. Its standards made the types steadily stricter and added little to what they could say. C89 brought function prototypes, `void *`, `const`, `volatile`, and the aliasing rule that C99 reworded around "effective type". C99 added `restrict` and the fixed-width names of `<stdint.h>`; C11 added `_Atomic`, `_Alignas` and `_Generic`; C23 added `typeof`, `_BitInt(N)` and a limited `auto` for local variables. Half a century on, a C type still cannot state its byte order or its overflow policy, and C still has no tagged sum, no checked generic function and no range type. Much of what the types gained instead was a list of things the programmer may no longer do with them, each one an assumption handed to the optimizer, and Chapter 1 counted the cost among its footguns. The portable assembler's types stopped describing the machine faithfully and never learned to describe the program.

C4 takes up both jobs and keeps them apart, which is the first principle of Chapter 2. Representation and machine semantics come first, because they are what C once had and lost: the five axes of this chapter finish what `char` and `int` began, with clean hooks where logical rules attach. The logical side is layered on top—distinct nominal types in §3.7, tagged sums and linear views in Chapter 6, refinements and mobility in Chapter 7, erased units and algebraic laws in Chapter 8, and `where`-bounded generics in Chapter 9—and never hides a bit to get its proofs: generics specialize per concrete type (monomorphization) so every value stays a direct type, refinements and units erase before code generation, sums take explicit bit layouts when needed, and type inference stays local so function boundaries remain explicit.

## §3.2 — Raw Storage and Interpretation Adjectives

At the floor of the type system sits raw, uninterpreted storage: `bit8`, `bit16`, `bit32`, `bit64`, and arbitrary fixed inline widths (`bitN`, `u256`, `u4096`). A bare `bit32` is thirty-two raw bits in a register or wire slot. You can shift it, mask it, or copy it without pretending those bits are already a signed integer.

Attaching an **interpretation adjective** tells the compiler what arithmetic means on those bits:
- `signed` (two's complement `tc` by default; extensible to sign-magnitude `sm` and ones'-complement `oc` for historic or wire-format hardware).
- `unsigned`.
- `float` (IEEE 754 binary floating-point, the standard hardware format for `float` and `double`).
- Exact decimal fixed-point (Chapter 8).

If you only ever wrote Python or JavaScript, two terms here deserve concrete numbers right away. An **`unsigned`** N-bit integer uses every bit for non-negative values (`u8` holds `0..255`). A **`signed`** N-bit integer uses the same N bits to hold both negative and non-negative numbers (`i8` holds `-128..127`). Three hardware encodings exist in computing history for 8 bits:

| Value | Two's Complement (`tc`) | Ones'-Complement (`oc`) | Sign-Magnitude (`sm`) |
|---|---|---|---|
| `+1` | `00000001` | `00000001` | `00000001` |
| `0` | `00000000` (unique) | `00000000` or `11111111` (`-0`) | `00000000` or `10000000` (`-0`) |
| `-1` | `11111111` (flip bits + 1) | `11111110` (flip bits) | `10000001` (sign bit + 1) |
| `-128` | `10000000` | not representable | not representable |

1970s C had to run on ones'-complement and sign-magnitude computers (each burdened with two distinct zeros, `+0` and `-0`), which is why early C left signed overflow unspecified. Modern CPUs are universally **two's complement**, where one unique zero exists and a single hardware adder circuit handles both addition and subtraction (`x - y = x + (~y + 1)`).

Familiar systems type names are exact, zero-magic aliases, while C separates abstract keywords (`int`, `long`) from `<stdint.h>` width macros and has no arbitrary-width `u256` integer:

```c
// Standard C: integer sizes vary by platform without <stdint.h>
#include <stdint.h>
uint8_t  b = 0xff;            // `long` varies on LP64 vs LLP64
int32_t  k = -1;
double   d = 1.0;
struct u256 { uint64_t limbs[4]; };   // manual multi-word math
```
```c4
// C4: bitN raw storage + orthogonal interpretation adjectives
u8  is bit8  unsigned    i32 is bit32 signed   f64 is bit64 float
u16  is bit16 unsigned    i64 is bit64 signed    usize, isize
let raw bit32 := 0xdead_beef; // uninterpreted 32 raw wire bits
let big u256  := 1 << 200;    // native inline 256-bit integer
```

## §3.3 — The Five Orthogonal Axes

Every C4 type occupies a point across five independent dimensions:

| Axis | Adjectives and Forms | Default |
|---|---|---|
| **1. Base / Width** | `bitN`, `u8..u64`, `i8..i64`, `f32`/`f64`, `bool`, `void`, `codepoint`, `decimal(p,s)`, `rational`, `bignum`, `version` | Explicit |
| **2. Layout** | `le`, `be`, `pdp` (`me`), `bytes(3,4,1,2)`, `align(N)`, `packed`, `layout { ... }` | Native host |
| **3. Semantics** | `wrap`, `nowrap`, `sat`, `trap`, `promote`, rounding (`round_half_even`, `round_half_up`, `truncate`), `where ... else ...` | `wrap` (integers) |
| **4. Storage** | `[N]T`, `[..N]T`, `[1..N]T`, `[1..]T`, `[..]T`, `pinned`, `movable`, `in static \| heap \| arena(a)` | Stack / pinned when bounded |
| **5. Sharedness / Sync** | `local`, `shared`, `atomic relaxed \| acquire \| release \| seq_cst`, `mmio` | `local` |

Because the axes are orthogonal, combining them requires no combinatorial explosion of special library types. Big-endian saturating 16-bit integers aligned to 4 bytes are simply `u16 be sat align(4)`:

```c
// Standard C: alignment uses _Alignas; packing is non-standard;
// byte order and saturation require manual helper functions
_Alignas(4) uint16_t sensor_be;
struct __attribute__((packed)) wire_rec {
    uint8_t t; uint32_t v;
};
```
```c4
// C4: layout, semantics, and packing compose in the type
let sensor u16 be sat align(4) := read_adc();
packed struct WireRec { tag u8; val u32 be; }
```

Two physical terms on Axes 2 and 4 shape every struct you write:
- **Alignment and padding:** CPUs load a 4-byte `u32` fastest when its memory address is a multiple of 4 (`align(4)`), so compilers normally insert invisible **padding** gap bytes between struct fields unless `packed` forbids gaps.
- **Stack, heap, and static storage:** `stack` memory lives inside the current function's call frame and vanishes automatically on return; `heap` memory is explicitly requested from an allocator and lives until freed; `static` memory sits at one fixed program-lifetime address.

## §3.4 — Byte Order in the Type: Big, Little, PDP-11, and GUIDs

Endianness is a property of the data, not a comment for the reader. C4 supports little-endian (`le`), big-endian (`be`), PDP-11/VAX middle-endian (`pdp` or `me`, laying out `0x12345678` as `34 12 78 56`), and arbitrary byte permutations via `bytes(...)` (covering mixed-endian formats like Microsoft GUIDs and legacy disk superblocks). Storing the 4-byte hexadecimal number `0x12345678` at byte offsets `+0` through `+3` looks like this in memory:

| Byte Order | Offset +0 | +1 | +2 | +3 | Where Used |
|---|---|---|---|---|---|
| Big-endian (`be`) | `12` | `34` | `56` | `78` | Network packets, human reading order (most significant byte first) |
| Little-endian (`le`) | `78` | `56` | `34` | `12` | x86-64, AArch64, RISC-V (least significant byte first) |
| Middle-endian (`pdp`/`me`) | `34` | `12` | `78` | `56` | Historic PDP-11 and VAX 32-bit words |
| Custom (`bytes(3,4,1,2)`) | `56` | `78` | `12` | `34` | Mixed wire formats (such as Microsoft GUIDs) |

```c4
pub struct PacketHeader {
    version u8;
    flags   u8;
    length  u16 be;                 // big-endian network order
    stamp   u32 pdp;                // PDP-11 / VAX mid-endian
    guid0   u32 bytes(3, 4, 1, 2);  // custom byte permutation
}
```

On an x86-64 host, reading `hdr.length` automatically emits the byte swap at the load boundary; on a big-endian host it compiles to a plain load. Compare the C code everyone writes by hand against C4:

```c
// Standard C: byte order & shuffles live in comments + macros
struct packet_hdr {
    uint8_t  version;
    uint8_t  flags;
    uint16_t length;   /* network big-endian: call ntohs()! */
    uint32_t stamp;    /* PDP-11 mid-endian: manual shuffle */
    uint32_t guid0;    /* GUID bytes(3,4,1,2): manual mask */
};
uint16_t n = ntohs(hdr->length);
uint32_t st = ((hdr->stamp >> 16) | (hdr->stamp << 16));
```
```c4
// C4: endianness is enforced by the type; load swaps on LE only
let n u16 := hdr.length;   // auto byte-swap on LE host load
hdr.length := n + 1;       // auto byte-swap on LE host store
let st u32 := hdr.stamp;   // middle-endian decoded cleanly

// Desugars to (on little-endian host like x86-64 / aarch64):
let n u16 := bswap16(load_raw_u16(@hdr.length));
store_raw_u16(@hdr.length, bswap16(n + 1));
// On a big-endian host, bswap16 compiles away to a direct load.
```

You cannot forget `ntohs()` because the byte order lives in the type.

## §3.5 — Honest Integers: Ending Overflow UB

C made signed integer overflow undefined behavior so compilers could prove loop termination and hoist index arithmetic, then quietly broke decades of defensive checks like `if (a + b < a)`.

C4 separates honesty from optimization by putting overflow policy on Axis 3:
- **`wrap`** (default): arithmetic wraps modulo 2^N, defined everywhere with zero UB. Like a car odometer rolling past `999999` back to `000000`, on an 8-bit `u8`, `255 + 1` wraps cleanly to `0`, and on a signed `i8`, `127 + 1` wraps to `-128`.
- **`nowrap`**: the programmer declares that overflow never occurs, and the compiler enforces it in every build. An operation is either proved not to overflow or checked when it runs, and a violation traps. The optimizer may rely on the range because it is enforced.
- **`sat`**: saturating arithmetic clamping at the type's minimum and maximum (indispensable for DSP (digital signal processing), audio, and control systems).
- **`trap`**: faults deterministically on overflow in every build mode.
- **`promote`**: result type statically widens to the next rank in the number tower (Chapter 8).

Optimizers keep every fast-loop proof they need, while ordinary integer math never turns into an invisible miscompilation trap:

```c
// Standard C: signed overflow is UB; saturation needs branch
int32_t w = a + b;            /* UB on signed overflow! */
int32_t t;
if (__builtin_add_overflow(a, b, &t)) { abort(); }
uint16_t s = (x > UINT16_MAX - y) ? UINT16_MAX : x + y;
```
```c4
// C4: explicit policy on Axis 3 (wrap is default and UB-free)
let w i32         := a + b;   // wraps modulo 2^32 (zero UB)
let t i32 trap    := a + b;   // deterministic fault on overflow
let s u16 sat     := x + y;   // hardware/clamped to 0..65535
let p u16 promote := x + y;   // widens statically to u32!
```

## §3.6 — Adjective Juxtaposition and Curly Aspect Escape Hatches

C4 bans angle brackets `<>` outside comparisons. Instead of `be<nowrap<u16>>`, adjectives sit beside the base noun in natural English order (order-free to the parser; conventionally *noun, layout, semantics, storage*):

```c
// Standard C: typedef carries width only; rules stay comments
typedef uint16_t port_t;      /* big-endian, 1..65535 */
typedef uint16_t sensor_t;    /* be, align 4, sat 0..1000 */
```
```c4
// Sugar (shorthand base + juxtaposed adjectives):
type Port  is u16 be nowrap where self in 1..65535;
type Frame is u32 le wrap align(4);

// Desugars to (canonical five-axis curly aspect block):
type Port is bit16 unsigned {
    order       = big,
    align       = 2,
    on_overflow = nowrap,
    range       = 1..65535,
    storage     = stack,
    sync        = local
};
```

When a type stacks many parameterized attributes and predicates, **curly aspect blocks** provide a clean verbose escape hatch that desugars to the exact same internal descriptor:

```c4
type Sensor is u16 {
    order       = big,
    align       = 4,
    on_overflow = saturate,
    range       = 0..1000
};
```

## §3.7 — Distinct Nominal Types and the Strict Triad

Unlike C's `typedef`, `type Meters is u32;` creates a distinct nominal type (identified by its declared name rather than just its underlying bit width). You cannot silently add `Meters` to `Seconds`, nor pass an unvalidated `u16` where a `Port` is expected.

C4 reinforces this clarity with a strict three-way split between compile-time definitions, equality checks, and runtime mutation:
- **`is`** defines compile-time types, constants, and symbol aliases (`type Port is u16 be;`, `const BUFSZ is 4096;`).
- **`=`** tests equality only, never assignment and never initialization.
- **`:=`** (Unicode `←`) initializes and mutates runtime bindings (`let` immutable, `var` mutable).

```c
// Standard C: typedef aliases interchange silently; = assigns!
typedef uint32_t meters_t;
typedef uint32_t seconds_t;
meters_t m = 10; seconds_t s = 5;
meters_t bad = m + s;         /* compiles with zero errors! */
if (m = 10) { ... }           /* assigns 10 instead of test! */
```
```c4
// C4: nominal types prevent mixing; is / := / = stay separated
type Meters is u32; type Seconds is u32;
let m Meters := 10; let s Seconds := 5;
let bad := m + s;             // COMPILE ERROR: distinct types!
if (m = 10) { ... }           // equality only; never mutates
```

Whenever you want to verify what defaults the compiler supplied, `--show-resolved` prints the fully expanded five-axis type of every variable and expression.

**Where these choices come from.** Much of this chapter has relatives elsewhere. "Too" marks a language that does the same thing, whether or not C4 took it from there.

| C4 choice | Elsewhere | What C4 does with it |
|---|---|---|
| `bit32`, raw uninterpreted storage | BCPL's one type is the machine word | interpretation is an adjective added on top |
| `u8`, `i32`, `f64` | Rust and Zig use these names too | each is an exact alias for storage plus adjective |
| Wide inline integers, `u256` | Zig has arbitrary widths too, and C23 has `_BitInt` | no allocator needed |
| Byte order in the type | Erlang's bit syntax and GNAT's `Scalar_Storage_Order` state it too | adds `pdp` and any permutation |
| Wrapping as the default | Java and Go define it too | one adjective changes the policy |
| `trap` | Ada and Swift check overflow too | chosen type by type |
| `type Meters is u32` | Ada's `type ... is`, with derived types distinct from their parents | the same distinction |
| `=` for equality, `:=` for assignment | ALGOL 60 and Pascal | adds `←`; `is` takes the compile-time definitions |

With representation fixed in the type, Chapter 4 repairs the operator ladder that acts on those values.

<!-- web-nav-bot -->
---

[← Chapter 2 — The Founding Principles](02-principles.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 4 — The Crown Jewel: The Operator Precedence Ladder →](04-precedence.html)
<!-- /web-nav-bot -->
