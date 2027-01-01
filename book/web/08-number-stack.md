<!-- web-nav-top -->
[← Chapter 7 — Refinements, Storage, Mobility, and Honest Strings](07-refinements-storage-strings.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 9 — Functional Programming Without Hidden Allocation →](09-functional.html)

---
<!-- /web-nav-top -->

# Chapter 8 — The Number Stack: Tower, COBOL PIC, Units, and Algebras

*Footguns solved: Silent integer promotions (Footgun #9) and weak `typedef` without decimal, unit, or algebraic safety (Footgun #10).*

Systems programmers do not live on `int` and `double` alone. Real software moves money (where binary floating-point loses pennies), drives physics and control hardware (where mixing meters and seconds crashes spacecraft), rotates 3D frames with quaternions, and solves linear systems with LAPACK (Linear Algebra Package, the standard numerical matrix library) matrices. C left all four domains to fragile macros, `typedef` comments, and manual scaling factors. C4 builds a clean, zero-overhead **Number Stack** directly into the type system.

## §8.1 — No Operator Overloading and the Static Number Tower

C4 **forbids ad-hoc user operator overloading.** You never have to wonder whether `a + b` allocates a socket or prints to stdout. Instead, numeric operators work cleanly over a **static compile-time Scheme-inspired number tower**:

**`integer` -> `rational` -> `decimal` -> `float` -> `complex`**

Four strict rules keep the tower systems-safe:
1. **Static lattice, never runtime tag-switching:** Mixed operands join statically at compile time, and `--show-resolved` prints every promotion. There is no hidden runtime boxing or dynamic tag dispatch.
2. **Fixed-width integers stay fixed-width:** Two fixed-width integers join to a fixed-width integer (`a / b` truncates cleanly, keeping classic C and V7 Unix behavior untouched). Exact rational division occurs only when a rational participates in the expression.
3. **`promote` on the semantics axis:** Alongside `wrap`, `trap`, and `sat`, `u16 promote` statically widens the result type to the next tower rank instead of wrapping or trapping.
4. **Visible allocators and zero-cost opt-in:** Unbounded `bignum` and `rational` always require a visible allocator in the type; arbitrary fixed-width inline integers (`u256`, `u4096`) need none. An exact unbounded compile-time tower is available in every build (even freestanding kernels) for constant folding (`2^100`), while runtime tower routines are linked only when called (zero bytes in the binary if unused via guaranteed DCE). Explicit `exact` and `inexact` casts prevent silent lossy contagion.

The layout axis applies across the entire tower: limb width, endianness, and sign representation for bignums; normalized vs. unnormalized positive-denominator layouts for rationals; interleaved (`re,im` or `im,re`) vs. split-array layouts for complex numbers.

```c
// Standard C: explicit cast widen; bignum needs GMP/extern
uint16_t a = 50000, b = 50000;
uint32_t sum = (uint32_t)a + (uint32_t)b; /* forget -> wrap! */
mpz_t big; mpz_init(big); mpz_ui_pow_ui(big, 2, 100);
```
```c4
// C4: static tower widen + visible allocator on bignum/rational
let a u16 promote := 50000; let b u16 promote := 50000;
let sum := a + b;             // inferred static u32 (`promote`)
const BIG is 2^100;           // comptime exact fold (0 heap)
var dyn_big bignum in arena(math_arena) := BIG;
```

## §8.2 — COBOL PIC Representation and Rounding Modes

COBOL solved commercial and financial representation sixty years ago, then wrapped it in punch-card syntax. C4 adopts COBOL's **five sound representation features** while discarding display-editing pictures (`Z`, `*`, `$`, `CR`/`DB`) and opaque positional PIC strings:

1. **Exact decimal fixed-point rank:** Packed BCD (Binary-Coded Decimal, storing two decimal digits per byte so base-10 money stays exact), zoned decimal, and IEEE 754 `decimal64`/`decimal128`.
2. **Scale in the type:** Readable Ada `delta`/`digits`-style precision and implied-zero scaling (`decimal(9, 2)`), generalizing bit width to radix-dependent precision and scale.
3. **Non-two's-complement sign encodings:** Sign-magnitude, ones'-complement, and leading/trailing separate or overpunched signs for exact legacy and wire interop.
4. **Length tied to a sibling struct field (`OCCURS DEPENDING ON`):** Checkable slice bounds whose runtime count lives in a named sibling field of the same record.
5. **88-level condition names:** Named boolean predicates declared right beside the field they constrain.

**Rounding modes live on the semantics axis**, generalizing overflow policy to *"what happens when the exact mathematical result is not representable"*, and participate in the module's source-interface hash:

```c
// Standard C: manual scaled int64 cents, macros, unchecked FAM
#define STATUS_OPEN 1
struct order_batch {
    uint8_t  status;
    uint16_t n_items_be;
    int64_t  items_cents[];   /* n_items length unchecked! */
};
int64_t tax_round(int64_t raw); /* manual rounding helper */
```
```c4
type Money is decimal(18, 2) round_half_even; // bankers'
type Tax   is decimal(18, 2) round_half_up;   // mandated
type Exact is decimal(18, 2) trap;            // exact cents

// COBOL OCCURS DEPENDING ON + 88-level conditions on a record:
pub struct OrderBatch {
    status  u8 where is_open := (self = 1),
                     is_filled := (self = 2);
    n_items u16 be;
    items   [n_items]Money;   // length tied to `n_items`!
}
```

Because `items` depends on `n_items`, `OrderBatch` has no fixed compile-time size and lives behind a view, pointer, or explicit allocator rather than as a bare stack value or array element.

## §8.3 — Erased Compile-Time Units of Measure

Modeled on F# (not runtime unit wrappers like Frink), C4 checks physical dimensions at compile time via an exponent vector over base dimensions (`m / s * s = m`; addition requires identical vectors) and **erases the dimensions before codegen** for zero runtime cost.

Two C4 upgrades go beyond F#:
- **Rational dimension exponents:** `sqrt(area) = length` works directly in the type system instead of restricting exponents to integers.
- **Scale kept in the type:** While dimensions erase, scale factors (`cm` = dimension `length` with scale `10^-2`) remain in the type, reusing the decimal fixed-point rescale machinery and surfacing cleanly in `--show-resolved`. Pure dimensionless cancellations pass straight into `sin`, `log`, and `exp`.

```c
// Standard C: typedef double catches ZERO unit or scale errors!
typedef double meters;
typedef double seconds;
meters bad = dist + elapsed;   /* compiles -> Mars bug! */
double total = dist_m + off_cm * 0.01; /* manual scale factor */
```
```c4
// C4: rational unit exponents & scale checked, erased cleanly
let v     f64 m/s := dist / elapsed;     // OK: m / s
let d     f64 m   := v * dt;             // (m/s) * s -> m
let side  f64 m   := sqrt(area_m2);      // rational: sqrt(m^2)
let total f64 m   := dist_m + offset_cm; // scale 10^-2 checked
let err           := dist + elapsed;     // ERROR: m + s!

// Sugar -> Desugaring (erased to machine ops before codegen):
//   let d f64 m := v * dt;
let d_raw f64 := v_raw * dt_raw;         // 1 FMUL, 0 wrapper!
```

## §8.4 — Parameterized Algebras and Optimizer Law Flags

Complex numbers, quaternions, octonions, polynomials, vectors, and matrices unify under a single parameterized construct: **shape + product rule + element type drawn from the tower**:

```text
complex    = shape [2]    product complex
quaternion = shape [4]    product hamilton
octonion   = shape [8]    product cayley_dickson
polynomial = shape [n]    product convolution
vector     = shape [n]    product none
matrix     = shape [n, m] product matmul
```

Split-complex numbers, dual numbers (forward-mode automatic differentiation), and Clifford algebras fall out of the exact same construct for free.

Every algebra carries **algebraic law flags** (`commutative`, `associative`, `alternative`, `has_inverse`, `ordered`). The optimizer consults each type's laws instead of global compiler flags, so it never illegally reorders quaternion products or reassociates octonions or IEEE floats. Division `/` is left undefined on non-commutative algebras (requiring explicit left/right inverse or a named matrix solve). Physical layout choices (`row_major`/`col_major`, `w,x,y,z` vs. `x,y,z,w`, SIMD-padded (Single Instruction, Multiple Data: CPU vector instructions operating on multiple numbers in parallel) `vec3` with 3 logical components in 16 bytes) live cleanly on the layout axis:

```c
// Standard C: hand-rolled quaternion & raw BLAS dim indices
typedef struct { float w, x, y, z; } quat_t;
quat_t q = quat_mul(quat_mul(q_yaw, q_pitch), q_roll);
double c[4 * 2];              /* 4x3 * 3x2 dims unchecked! */
cblas_dgemm(CblasColMajor, CblasNoTrans, CblasNoTrans,
            4, 2, 3, 1.0, a, 4, b, 3, 0.0, c, 4);
```
```c4
// C4: law flags preserve non-commutativity; static dims
let rot  quaternion(f32) := q_yaw * q_pitch * q_roll;
let back quaternion(f32) := rot * inv(q_roll); // right-inverse

let a matrix[4, 3](f64) col_major := ...;
let b matrix[3, 2](f64) col_major := ...;
let c matrix[4, 2](f64) col_major := a * b;   // shape verified!
```

**Where the rest comes from.** The tower is Scheme's, decimals and condition names are COBOL's, scale follows Ada and units follow F#. For the others:

| C4 choice | Elsewhere |
|---|---|
| No user operator overloading | C and Go have none either |
| `exact` and `inexact` | Scheme has procedures of the same names |
| Named rounding modes | IEEE 754 and Python's `decimal` name them too |
| Product rules `hamilton` and `cayley_dickson` | named for the mathematics |
| Law flags | Fortress let a type declare that an operator is associative or commutative |
| Column-major matrices and stride | Fortran and LAPACK |

With numeric types honest and units erased, Chapter 9 brings functional pipelines and comprehensions down to single-pass loops with zero hidden allocation.

<!-- web-nav-bot -->
---

[← Chapter 7 — Refinements, Storage, Mobility, and Honest Strings](07-refinements-storage-strings.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 9 — Functional Programming Without Hidden Allocation →](09-functional.html)
<!-- /web-nav-bot -->
