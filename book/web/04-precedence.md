<!-- web-nav-top -->
[← Chapter 3 — Representation in the Type: The Five Axes](03-representation.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 5 — Syntax Niceties That Pay Rent →](05-syntax-niceties.html)

---
<!-- /web-nav-top -->

# Chapter 4 — The Crown Jewel: The Operator Precedence Ladder

*Footgun solved: C's broken operator precedence (`a & b == c`, `1 << 14 + 256`, `a < b < c`, `if (x = 5)`, and `^` squandered on XOR) (Footgun #11).*

If C4 has a crown jewel, this precedence ladder is it.

## §4.1 — Fifty Years of Bitwise Confusion and Unix Compiler Forensics

Every C programmer eventually writes `if (flags & MASK == MASK)` and burns an hour discovering that C parsed it as `flags & (MASK == MASK)`. Every kernel programmer eventually writes `1 << shift + 1` (a *bit shift* slides all bits left or right to multiply or divide by a power of two) and gets `1 << (shift + 1)` instead of `(1 << shift) + 1`. Dennis Ritchie himself explained why it happened: in early B and earliest C, `&` and `|` served double duty for both bitwise masking (using a bit pattern, or *mask*, to test or isolate individual bits) and logical `if` conditions (`if (a==b & c==d)`) before `&&` and `||` existed, so `&` got anchored *below* `==`. Once `&&` and `||` arrived, too much Unix kernel code already existed, and the accident hardened into fifty years of bug reports.

When we excavated the actual compiler source trees across Research Unix (V4, V5, V6, V7, 32V, and System III) in August 2026, we uncovered an even more startling historical fact:
- Ritchie's PDP-11 `opdope[]` tables (`c05.c`) in V4, V5, V6, and V7 (1974 through 1979) are byte-for-byte identical in precedence, and they put **`|` and `^` at the exact same precedence level (15, octal `017161`)**, left-associative. In V4 through V7 C, `a | b ^ c` parsed as `(a | b) ^ c`, not ANSI C's `a | (b ^ c)`.
- Steve Johnson's `pcc` in 32V (1979, `cgram.y`: `%left OR` / `%left ER` / `%left AND`) split `|` and `^` into separate tiers.
- **System III (1980) shipped both compilers in the same OS release** (PDP-11 `c05.c` co-equal `017161` vs. VAX `cgram.y` split). The exact same expression `a | b ^ c` parsed two different ways depending on target CPU.

C's precedence table was never a monument of mathematical necessity. It was a stack of 1970s accidents frozen in amber. C4 replaces it with a single, transparent rule anyone who has finished high school math can reconstruct from memory.

## §4.2 — The High-School BEDMAS Rule: From BEDMAS to BERLDMAS

The first design rule of C4's precedence ladder is, **anyone who has taken high school math already knows the upper half of the table.**

Every twelve-year-old learns **BEDMAS**: Brackets, Exponents, Division and Multiplication, Addition and Subtraction. You do not relitigate what every human being learned in school. When an early draft of C4 considered the Zig and Pony "parenthesize-to-mix" approach (making mixed shifts and arithmetic, or even `a * b + c` in Pony, a compile error), that rule was rejected on the spot: *high school BEDMAS stays intact.*

From BEDMAS, the C4 ladder grew in three natural steps:
1. **BEDMAS to BERLDMAS:** Insert Right shift (`>>`) and Left shift (`<<`) right at the Exponent rung, above Division and Multiplication, because shifting by `n` *is* scaling by `2^n` (base-2 exponentiation). Just as `D` and `M` in BEDMAS are co-equal left-to-right (not all divisions before all multiplications), `R` and `L` (`>>` and `<<`) are co-equal left-to-right.
   - Note the one subtle edge case tested during the chronicle: `a * b << c` gives the same mathematical value whether shift sits above or alongside `*` (though fixed-width overflow can still differ), whereas `a / b << c` diverges immediately (`10 / 3 << 1` is `10 / 6 = 1` when shift is above `/`, vs. `3 << 1 = 6` when co-equal). Placing shift strictly above `* / %` won because the monotonic scaling gradient (`Exponent > Shift > Multiply > Add`) stays unbroken.
   - We also tested and explicitly discarded the heuristic *"least expected usage gets tighter precedence."* Bitwise `&` disproved it immediately: alignment (`base + offset & MASK`) wants `&` looser than `+`, while flag testing (`x & FLAG = FLAG`) wants `&` tighter than `=`. Semantic grouping consistency, not rarity, governs the table.
2. **BERLDMAS to BERLDMASAXOE:** Extend the exact same downward descent below `+ -` into the bitwise operators (`&`, `#`/`⊕`, `|`), which are carry-free, bit-local restrictions of arithmetic, and seat comparison (`=`, `<>`, `<`, `<=`, `>`, `>=`) beneath them as the predicate seam.
3. **BERLDMASAXOE to BERLDMASAXOCL:** Seat the keyword boolean combinators (`and`, `xor`, `or`) at the floor below comparison, where they consume the booleans that comparisons produce.

You never have to memorize the acronym, because the shape *is* the mnemonic: **high school BEDMAS on top, carry-free bitwise product/sum/join underneath, comparison at the value-to-boolean seam, and boolean product/sum/join at the floor.**

## §4.3 — The Fifteen-Tier Monotonic Ladder

From tightest (Tier 1) to loosest (Tier 15):

| Tier | Role | Operators (ASCII / Unicode) | Assoc | Key Semantics |
|---|---|---|---|---|
| 1 | **Postfix** | `f(...)`, `a[...]`, `.field`, `as T`, `x++`, `x--` | Left | `?` reserved for `tunion` error-prop |
| 2 | **Unary (ALL tight)** | `~`/`¬`, `not`, `@`, `!`, `-`, `+`, `++x`, `--x` | Right | **Position B:** every unary binds tighter than every binary op |
| 3 | **Exponent** | `^` | **Right** | `a^b^c = a^(b^c)`; typed `c4_pow*`, never `pow()` |
| 4 | **Shift (base-2 exp)** | `<<` `>>` | Left | Exponent tier, above `*` (`x << n = x * 2^n`) |
| 5 | **Multiplicative** | `*` `/` `%` | Left | Linear scaling (co-tier, L to R) |
| 6 | **Additive** | `+` `-` | Left | Offset (co-tier, L to R); `x - y` is `x + (-y)` |
| 7 | **Bitwise AND** | `&` | Left | Boolean-ring product (1/4 true) |
| 8 | **Bitwise XOR** | `#` / `⊕` (U+2295) | Left | Boolean-ring sum mod 2 (2/4 true) |
| 9 | **Bitwise OR** | `|` | Left | Boolean-ring join (3/4 true) |
| 10 | **Range** | `..` (inclusive), `...` (exclusive) | Non-assoc | `0..255` includes `255` |
| 11 | **Comparison** | `=` `<>`/`≠` `<` `<=`/`≤` `>` `>=`/`≥` `in` | **Chain** | Value-to-boolean seam; middle evaluated once |
| 12 | **Logical AND** | `and` | Left | Word-only, short-circuit, boolean product |
| 13 | **Logical XOR** | `xor` | Left | Word-only, evaluates both operands, boolean sum |
| 14 | **Logical OR** | `or` | Left | Word-only, short-circuit, boolean join |
| 15 | **Assignment & Mini-Folds** | `:=`/`←`, `+= -= *= /= %= <<= >>= ^= &= \|= #=` | **Right** | Expression yielding value; multi-arg `x += a, b, c` |

## §4.4 — Pascal's Gradient Finished and the Bitwise Paradox Dissolved

Niklaus Wirth started this gradient in Pascal (putting `and` at multiply and `or` at add); C4 finishes Pascal's gradient across all three arithmetic bands.

Two surgical moves relative to C (lifting `<<` and `>>` above `*`, and dropping comparison below `|`) dissolve the infamous `&` paradox in one stroke:
- Alignment (`base + offset & ~7`) needs `&` **looser** than `+`.
- Flag testing (`status & READY = READY`) needs `&` **tighter** than `=`.

C satisfied neither cleanly because it wedged `==` right in the middle between `+` and `&`. Go lifted `&` above `+` (fixing flag tests at the cost of breaking alignment). By placing the entire bitwise band **below `+ -` and above comparison**, C4 satisfies both idioms simultaneously with zero parentheses:

```c
// Standard C: & below == forces parens on every flag test;
// << below + mis-groups; chained <= always evaluates true!
size_t   aligned = (base + offset) & ~((size_t)7);
bool     ready   = (status & READY) == READY;
uint32_t mask    = (1u << 4) + 1;
bool     ok      = (0 <= idx && idx < len) && ready;
```
```c4
// C4: arithmetic > shift > bitwise > comparison > logic
let aligned usize := base + offset & ~7;
let ready   bool  := status & READY = READY;
let mask    u32   := 1 << 4 + 1;            // (1 << 4) + 1 = 17
let ok      bool  := 0 <= idx < len and ready;
```

## §4.5 — Repeating Boolean-Ring Algebra and the Visual Wall

Early drafts tried leaving bitwise `& ^ |` and logical `and xor or` as flat co-equal tiers until a single real condition (`if admin or active and verified`) proved that every reader expects `and` to bind tighter than `or`. Ordering both bands identically exposes the repeating Boolean-ring (GF(2), two-element finite-field arithmetic modulo 2) motif:
1. **Product** (`&`, `and`): distributes over sum; true for 1 of 4 input pairs (tightest).
2. **Sum mod 2** (`#`, `xor`): carry-free addition; true for 2 of 4 input pairs.
3. **Lattice join** (`|`, `or`): broadest combiner, `a ⊕ b ⊕ (a & b)`; true for 3 of 4 input pairs (loosest).

Bitwise operators are strictly **sigils** (`&`, `#`, `|`, `~`); logical operators are strictly **words** (`and`, `xor`, `or`, `not`). Because `&` and `and` sit six tiers apart, they never look like one-character typos of each other (unlike C's `&` vs. `&&`). Unicode lookalikes `∧` and `∨` were deliberately excluded so `∧` can never be misread as `^`.

## §4.6 — Reclaiming Caret for Exponentiation and Typed Lowering

C squandered `^` on bitwise XOR, breaking the notation shared by ALGOL 60, BASIC, TeX, Knuth, and Iverson's J. C4 reclaims `^` for right-associative exponentiation (`2^3^4 = 2^(3^4)`). Bitwise XOR moves to `#`, a character C4 has free because it has no textual preprocessor, with `⊕` (U+2295) as its Unicode alias. The meaning is the Boolean identity `A ⊕ B = (A ∧ ¬B) ∨ (¬A ∧ B)`.

Building the expression parser surfaced a lowering trap: **`^` must never lower to C's `pow()`.** Because `pow()` returns `double`, `flags | 2 ^ bit_pos` immediately fails to compile in C's bitwise band (the exact place powers of two are used). C4 lowers `^` to typed helpers (`c4_powi`, `c4_powu`, `c4_powf`, `c4_pow`) with `_Generic` fallback only for untyped identifiers.

## §4.7 — Shifts at the Exponent Tier and the Negative-Shift Caveat

`x << n` is literally `x * 2^n`, base-2 exponentiation folded into a scale. Almost no mainstream language seats shift this high: Python has `**` near the top yet still drops `<<` and `>>` below `+` like C; Lua puts `^` at the top and drops shift; Go, Nim, and PARI/GP lift shift only to `*`; Algol W (which put shift above `*`) is C4's closest historical ancestor.

One hardware honesty caveat belongs explicitly in the spec: on signed negative integers, arithmetic right shift (ASR, which copies the sign bit downward so negative numbers stay negative) rounds toward negative infinity (`(-7) >> 1 = -4`), whereas integer division truncates toward zero (`(-7) / 2 = -3`).

```c
// Standard C: right shift of negative signed int was imp-def
// before C23; integer division truncates toward zero
int s = (-7) >> 1;   /* -4 on two's-complement (imp-def C99) */
int q = (-7) / 2;    /* -3 (truncates toward zero) */
```
```c4
// C4: arithmetic right shift defined cleanly on negative i32
let s i32 := (-7) >> 1;   // -4 (defined two's-complement ASR)
let q i32 := (-7) / 2;    // -3 (truncates toward zero)
```

## §4.8 — Tight Unary Minus: The Excel and Trit Ruling

What does `-3^2` mean? After testing all three alternatives (initially making `-2^2` a parse error, then briefly trying Position A with additive-tier `-` via the newLISP identity `-x = 0 - x` where `-3^2 = -9`), C4 settled decisively on **Position B (the Excel and Trit Ruling): all unary operators bind tightly at Tier 2**, including unary `-` and `+`:

```c
// Standard C: no ** or ^ exponentiation; unary - binds tightly
double sq = pow(-3, 2);     /* 9.0; write -pow(3, 2) for -9 */
int asr   = -a >> b;        /* (-a) >> b */
```
```c4
// C4: ALL unaries bind tight at Tier 2 (Excel / Trit Ruling)
-3^2      // (-3)^2 = 9   (write -(3^2) or 0 - 3^2 for -9)
-a >> b   // (-a) >> b    (matches C!)
x - 3     // binary subtraction (identical to x-3)
```

Two proofs settled the debate permanently:
1. **The trit (ternary digit, a base-3 digit) intuition:** In balanced ternary, the digits are literally `{-1, 0, +1}`. Negative three (`-3`) is one atomic value carrying its own sign, just as `i` in complex numbers stands atomically for `sqrt(-1)`. Excel and Google Sheets got `-3^2 = 9` right. Python, Ruby, Fortran, Julia, Lua, PARI/GP, and Wolfram Alpha defended `-9` by rewriting negation as multiplication by `-1` (`-1 * 3^2`), letting multiplication's precedence drag the sign right off its operand. JavaScript refused to pick and turned `-3**2` into a `SyntaxError`.
2. **The `-a >> b` killer bug:** During `faceparser` testing, putting unary `-` at the additive tier silently parsed `-a >> b` as `-(a >> b)`, diverging from C's `(-a) >> b` on every odd negative integer (`-(7 >> 1) = -3` vs. `(-7) >> 1 = -4`). Tight unary binding guarantees `-a >> b` matches C, while syntactic position already separates infix subtraction (after a complete operand) from prefix negation (no left operand) with zero whitespace sensitivity.

## §4.9 — Four-Pillar Hardware Honesty and No Silent Grouping

Four hardware-honest identities unify the ladder and serve as exact semantic desugarings:
1. `shift` is base-2 exponentiation (one rung below `^`).
2. `x - y` is semantically `x + (-y)` (a two's-complement adder has one control line, not a separate subtractor; subtraction inherits `+`'s `wrap`/`sat`/`trap` overflow behavior automatically).
3. `bitwise op` is the logical op applied per bit in parallel, and `#` (`⊕`) is the Boolean-ring sum `(a & ~b) | (~a & b)`.
4. `~x` and `not x` are XOR with all-ones of target width (N bits for `~`, or 1 bit after OR-reduce for `not`).

```c4
// Sugar -> Semantic Desugaring (Four Identities + Typed ^):
// 1. Shift as base-2 scaling:
x << n          // -> x * (2 ^ n)
x >> n          // -> floor(x / (2 ^ n))  (ASR on signed)

// 2. Subtraction as two's-complement add (inherits + policy):
x - y           // -> x + (-y)  =  x + (~y + 1)

// 3. Bitwise XOR (# / ⊕) as AND-OR Boolean identity:
a # b           // -> (a & ~b) | (~a & b)

// 4. Bitwise ~ and `not` as XOR with all-ones at two widths:
~x              // -> x # (~0)             (N-bit all-ones)
not x           // -> 1 # or_reduce(x)    (1-bit truth value)

// 5. Typed exponentiation (never C libm double pow()!):
flags | 2 ^ k   // -> flags | c4_powu(2, k)
```

A companion standing principle governs any future operator addition: **no silent grouping where reasonable readers disagree.** If two readings each carry real intellectual weight and neither the gradient nor hardware identity decides between them, the parser refuses to guess silently and requires parentheses.

## §4.10 — Chainable Comparisons and Assignment Mini-Folds

Every "sugar" operator in C4 has a mechanical, zero-surprise desugaring. Two deserve full walkthroughs because their edge cases trap careless implementations: **chainable comparisons** and **assignment mini-folds**.

### Comparison Chaining: Desugaring and Every Gotcha

Humans read `a < b < c` by mentally doubling `b` and inserting `and`. During the May 2026 chronicle debate, an early slip briefly wrote `(a < b) | (b < c)`, which fails immediately on `1 < 10 > 2` ("between" requires *both* halves to hold, so the implicit connective is always **`and`**). Because C4 rewrites the chain into `and` *before* any comparison-of-a-comparison can form, C's boolean-vs-integer bug becomes unconstructable.

Compare Standard C against C4's chaining desugarings:

```c
// Standard C: middle term repeated by hand in two comparisons
int t = next_byte();
if (0 <= t && t < expensive_limit()) { ... }
if (a == b && b == c) { ... }
```
```c4
// 1. 3-term range chain (C (0 <= x) <= 100 is ALWAYS TRUE):
// Sugar:
0 <= x <= 100

// Desugars to (middle term bound ONCE):
{
    let _t := x;
    (0 <= _t) and (_t <= 100);
}

// 2. Side-effecting or expensive middle operand!
// Naive expansion would call `next_byte()` TWICE!
// Sugar:
if (0 <= next_byte() < expensive_limit()) { ... }

// Desugars to (next_byte() called ONCE; right short-circuits):
{
    let _t u8 := next_byte();
    if ((0 <= _t) and (_t < expensive_limit())) { ... }
}

// 3. Multi-link chains (interior operands evaluated once):
// Sugar:
a < b < c < d

// Desugars to (each interior operand evaluated once):
{
    let _t1 := b;
    (a < _t1) and {
        let _t2 := c;
        (_t1 < _t2) and (_t2 < d);
    };
}

// 4. Chained equality `a = b = c`
// In C, `5 == 5 == 5` parses as `(5 == 5) == 5` -> FALSE!
// Sugar:
a = b = c

// Desugars to:
{
    let _t := b;
    (a = _t) and (_t = c);   // TRUE when a = 5, b = 5, c = 5
}

// 5. Mixed-direction chains (`a < b > c`, "b is a local peak"):
// Legal by rule, flagged by linter as likely direction typo.
// Monotonic chains (`a < b <= c`, `a <= b < c`) do NOT warn.
a < b > c    // -> { let _t := b; (a < _t) and (_t > c); }

// 6. The `a <> b <> c` non-transitivity trap!
// Inequality is NOT transitive! For a = 1, b = 2, c = 1:
//   (1 <> 2) and (2 <> 1) is TRUE even though a = c!
// Linter warns; write `a<>b and b<>c and a<>c` for distinct.
a <> b <> c  // -> { let _t := b; (a <> _t) and (_t <> c); }
```

One final subtlety from Chapter 5's semantic versions (and IEEE floats): on **non-trichotomous values** (values where `a < b`, `a = b`, and `a > b` can all be false at once, such as IEEE `NaN`, or semver strings carrying build metadata such as `v1.0.0+alpine` vs. `v1.0.0+musl`), `not (a > b)` is not equivalent to `a <= b`. Because chaining always expands strictly to the written operators joined by `and`, `0.0 <= nan <= 1.0` cleanly evaluates to `false` without hidden negation rewrites.

### Assignment and Compound `op=` Mini-Folds: Complete Desugaring

Assignment in C4 is a right-associative expression yielding the assigned value, and the entire compound-assignment family (`+=`, `-=`, `*=`, `/=`, `%=`, `<<=`, `>>=`, `^=`, `&=`, `|=`, `#=`) is unified as **mini-folds** where `:=` is the identity element:

```c
// Standard C: separate statement per operand; no ^= pow-assign
total += subtotal; total += tax; total += shipping;
crc ^= b0; crc ^= b1; crc ^= b2; crc ^= b3;
x = c4_powi(x, power);
```
```c4
// 1. Plain `:=` is the identity mini-fold (right-associative):
x := y := z := 0;         // -> x := (y := (z := 0))

// 2. Two-element mini-fold `x op= e` -> `x := fold(op, x, e)`:
x += delta;               // -> x := fold(+, x, delta)
x ^= power;               // -> x := fold(^, x, power)
flags #= mask;            // -> flags := fold(#, flags, mask)

// 3. Side-effecting lvalue evaluated ONCE (not twice!):
table[next_slot()] += 1;
// Desugars to:
{
    let _slot @u32 := @table[next_slot()];
    !_slot := !_slot + 1;
}

// 4. Multi-argument mini-fold `x op= a, b, c`:
total += subtotal, tax, shipping;
// -> total := (((total + subtotal) + tax) + shipping);
crc #= b0, b1, b2, b3;
// -> crc := ((((crc # b0) # b1) # b2) # b3);

// 5. Pre- and post-increment/decrement as 1-step mini-folds:
let a u32 := ++i;   // -> let a u32 := (i += 1);
let b u32 := i++;   // -> { let _old := i; i += 1; _old; }
```

Compound assignment is strictly `op=`, never V6 C's deprecated `=op`: **`x =- 4` is a hard syntax error.** And claiming `/=` for divide-assign is the exact structural reason not-equal moved from Ada/Haskell's `/=` to Pascal/SQL's `<>` (Unicode `≠`).

## §4.11 — Worked Examples: How Bad It Looks Any Other Way

The fastest way to see why C4's ladder matters is to line up every contested expression from the design sessions that breaks or looks absurd in other languages, side by side with C4.

### 1. Shift vs. Addition (`1 << 2 + 3`, `1 << 14 + 256`, `flags >> 3 + 1`)
```c
// Standard C (shift sits BELOW addition!):
1 << 2 + 3            // parses as 1 << (2 + 3) = 32
1 << 14 + 256         // parses as 1 << 270 (UB shift overflow!)
flags >> 3 + 1        // parses as flags >> 4
```
```c4
// C4 (BERLDMAS): shift is base-2 scaling, above * and +
1 << 2 + 3            // (1 << 2) + 3 = 7
1 << 14 + 256         // (1 << 14) + 256 = 16640
flags >> 3 + 1        // (flags >> 3) + 1
```

### 2. Scaled Array Indexing (`addr + index << 2` and `a + b << c`)
```c
// Standard C: shifts the ENTIRE sum, destroying pointer math!
addr + index << 2     // parses as (addr + index) << 2
a + b << c            // parses as (a + b) << c
```
```c4
// C4: shift scales the index first, then adds base address
addr + index << 2     // addr + (index << 2)  (4-byte stride)
a + b << c            // a + (b << c)
```

### 3. Shift vs. Multiplication and Division (`a * b << c` and `a / b << c`)
```c
// Standard C (shift below +): both ops group around + first;
// in Go/Nim/PARI-GP (shift co-tier with * /), left-to-right:
10 / 3 << 1           // (10 / 3) << 1 = 3 << 1 = 6
a * b << c            // (a * b) << c  (width overflow differs)
```
```c4
// C4 (shift strictly above * / %: unbroken scaling gradient):
10 / 3 << 1           // 10 / (3 << 1) = 10 / 6 = 1
a * b << c            // a * (b << c)
```

### 4. Shift Composing With Bitwise and Comparison (`a << b & c`, `a << b = c`, `(hi as u64 << 32) | lo`)
```c
// Standard C: casts & parens needed; << binds looser than +
(a << b) & c;
(a << b) == c;
((uint64_t)hi << 32) | lo;    // x86 RDTSC high+low combine
```
```c4
// C4: shift sits cleanly above both bitwise and comparison
a << b & c            // (a << b) & c
a << b = c            // (a << b) = c
(hi as u64 << 32) | lo // ((hi as u64) << 32) | lo
```

### 5. Bitwise Mask vs. Equality (`x & 1 == 0`, `x & FLAG == FLAG`, `a & b == c`)
```c
// Standard C: & sits BELOW == (dead bug from pre-&& B/C!):
if (x & 1 == 0)       // parses as x & (1 == 0) -> ALWAYS 0!
if (x & FLAG == FLAG) // parses as x & 1 (wrong bit tested!)
```
```c4
// C4: bitwise sits cleanly above comparison
if (x & 1 = 0)                  // (x & 1) = 0     (even check!)
if (x & FLAG = FLAG)            // (x & FLAG) = FLAG
if (mode & S_IFMT = S_IFBLK) {} // zero extra parens needed!
```

### 6. Alignment Masking AND Flag Testing Together (`base + offset & ALIGN_MASK = 0`)
```c
// Standard C: == wedged between + and & forces nested parens:
if (((base + offset) & ALIGN_MASK) == 0) { ... }
// Go / Pascal lift & up to *: breaks `base + offset & MASK`!
```
```c4
// C4: arithmetic > bitwise > comparison solves BOTH idioms!
let aligned usize := base + offset & ALIGN_MASK;
if (base + offset & ALIGN_MASK = 0) { ... }
```

### 7. Bitwise Sum-of-Products (`a & b | c & d`, `a | b & c`, `a & b # c`, `a # b | c`)
```c
// Standard C: uses ^ for bitwise XOR; same & > ^ > | order:
uint32_t x = a & b | c & d;   // (a & b) | (c & d)
uint32_t z = a & b ^ c;       // (a & b) ^ c   (^ is XOR here)
// (Ada refuses `and`/`or` mixed without parens -> compile err)
```
```c4
// C4: Boolean-ring GF(2) algebra (& > #/⊕ > |); ^ is exponent
let x u32 := a & b | c & d;   // (a & b) | (c & d)
let y u32 := a | b & c;       // a | (b & c)
let z u32 := a & b # c;       // (a & b) # c
let w u32 := a # b | c;       // (a # b) | c
```

### 8. Historic Unix `|` vs. `^` Schizophrenia (`a | b ^ c` and `b | c ^ a`)
```c
// Research Unix V4-V7 PDP-11 cc (opdope[] prec 15, 017161):
a | b ^ c   // parsed as (a | b) ^ c

// Standard ANSI C and 32V VAX pcc:
a | b ^ c   // parsed as a | (b ^ c)
// System III (1980) shipped BOTH compilers in the same OS!
```
```c4
// C4: uniform & > #/⊕ > | everywhere; ^ is exponentiation
a | b # c   // a | (b # c)  (identical on every CPU and era)
```

### 9. Exponentiation Composing With Arithmetic, Bitwise, and Comparison
```c
// Standard C: ^ is XOR, and pow() returns double!
uint32_t m = flags | (2 ^ bit_pos);    // BUG: XORs 2 ^ bit_pos!
uint32_t n = flags | pow(2, bit_pos);  // COMPILE ERROR: double!
```
```c4
// C4: ^ is typed exponentiation at Tier 3 (no double pow!)
2^3 * 4               // (2^3) * 4 = 32
2^3 + 4               // (2^3) + 4 = 12
2^3 = 8               // (2^3) = 8 -> true
flags | 2 ^ bit_pos   // flags | c4_powu(2, bit_pos)
const BIG is 2^100;   // exact compile-time bignum fold!
```

### 10. Right-Associative Exponent Towers and Negative Exponents (`2^3^4`, `2^-3`, `a^-3`)
```c
// Standard C: requires nested libm pow() returning double
double tower = pow(2, pow(3, 4));
double inv   = pow(2, -3);
// (Ada makes ** non-associative: 2 ** 3 ** 4 is compile error!)
```
```c4
// C4: right-associative tower; negative exponent is atomic
2^3^4                 // 2^(3^4) = 2^81 (NOT (2^3)^4 = 4096)
2^-3                  // 2^(-3)  = 0.125
a^-3                  // a^(-3)  (never a syntax error!)
```

### 11. Tight Unary Minus on Exponents (`-3^2`, `-2^2`, `-b ^ 2`, `-2^3`)
```c
// Standard C: pow(-3, 2) = 9.0, while -pow(3, 2) = -9.0;
// Python/Ruby/Fortran/PARI-GP bind ** tighter than unary -
// `-3**2` parses as -(3**2) = -9; JS gives SyntaxError!
double pos = pow(-3, 2);      // 9.0
double neg = -pow(3, 2);      // -9.0
```
```c4
// C4 (Excel, Sheets & Trit Ruling): ALL unaries tight at Tier 2
-3^2                  // (-3)^2 = 9   (write -(3^2) for -9)
-2^2                  // (-2)^2 = 4
-b ^ 2                // (-b)^2
-2^3                  // (-2)^3 = -8  (odd power agrees)
```

### 12. The `-a >> b` Killer Bug (`-7 >> 1` and `-a * b`)
```c
// Standard C and hardware ASR: unary - binds tighter than >>
int c_asr = -7 >> 1;  // (-7) >> 1 = -4 (rounds toward -inf)
// Additive-tier unary - would parse -7 >> 1 as -(7 >> 1) = -3!
```
```c4
// C4 (Position B): unary - tighter than >> and *, matches C!
let asr  i32 := -7 >> 1;  // (-7) >> 1 = -4
let prod i32 := -a * b;   // (-a) * b
```

### 13. Tight Unary Bitwise Complement (`~a & mask`)
```c
// Standard C: ~ binds tighter than binary ops
uint32_t masked = ~a & mask;  // (~a) & mask
```
```c4
// C4: ~ stays tight at Tier 2 (NOT demoted to Tier 8 XOR!)
let masked u32 := ~a & mask;  // (~a) & mask
```

### 14. Tight Unary `not` Guarded by Strong Typing (`not a = b`, `not a < b`, `not a and b`)
```c
// Standard C: ! binds tight AND silently casts bool to 0/1 int!
if (!a == b)          // (!a) == b -> compares 0/1 to b!
if (!a < threshold)   // (!a) < threshold -> compares 0/1!
```
```c4
// C4: ALL unaries stay at Tier 2; bool type catches typos!
not a and b           // (not a) and b
not a = b             // (not a) = b -> ERROR unless b is bool!
not a < threshold     // ERROR! Write `not (a < threshold)`
```

### 15. Chained Range Comparisons (`0 <= x <= 100`, `a < b < c`, `0 <= next_byte() < 128`)
```c
// Standard C (and C++, Java, PARI/GP):
if (0 <= x <= 100)    // (0 <= x) <= 100 -> ALWAYS TRUE!
                      // Even for x = 999999, C enters branch!
```
```c4
// C4: chains cleanly, middle term evaluated ONCE
if (0 <= x <= 100)            // (0 <= _t) and (_t <= 100)
if (0 <= next_byte() < 128)   // calls next_byte() ONCE
for ({ a := 1; b := 10; }; a < b < 100; { a++; b++; }) { ... }
```

### 16. Chained Equality, Direction Flips, and `a <> b <> c`
```c
// Standard C: chained equality evaluates left-to-right!
if (5 == 5 == 5)      // (5 == 5) == 5 -> 1 == 5 -> FALSE!
```
```c4
// C4: uniform doubling desugar across all comparison operators
if (a = b = c)        // (a = b) and (b = c) -> TRUE for 5=5=5!
if (a < b <= c)       // (a < b) and (b <= c)
if (a < b > c)        // (a < b) and (b > c)  (linter warns)
if (a <> b <> c)      // (a <> b) and (b <> c) (1<>2<>1 true!)
```

### 17. Producers Above Consumers (`0 <= x and x <= 100`, `a < b and c < d`)
```c
// Standard C: relational < binds tighter than && (as expected)
if (0 <= x && x <= 100) { ... }
// (Pascal puts `and` above `<`, making a < b and c < d error!)
```
```c4
// C4: comparisons produce booleans, logicals consume them
if (0 <= x and x <= 100)      // (0 <= x) and (x <= 100)
if (a < b and c < d)          // (a < b) and (c < d)
```

### 18. Logical `and > xor > or` (`admin or active and verified`)
```c
// Standard C: && > ||, but C has NO logical xor operator!
if (admin || active && verified) { ... }
bool lx = (a != 0) ^ (b != 0);   /* ugly C logical XOR idiom */
```
```c4
// C4: Boolean-ring law (and > xor > or)
if (admin or active and verified) // admin or (active and verified)
let lx bool := a xor b;           // evaluates both booleans
```

### 19. Assignment vs. Equality, R's `<-` Hazard, and V6 Unix Expression Idioms
```c
// Standard C: silent assignment inside an if condition
if (x = 5) { ... }    // overwrites x = 5, always true!
// Classic Unix idioms (kept cleanly in C4!):
while ((c = getchar()) != EOF) { ... }
if ((bp = getblk(dev, blkno))->b_flags & B_ERROR) { ... }
// (Compare R: `x <- 1` assigns, while `x < -1` compares!)
```
```c4
// C4: = is equality ONLY; := is right-assoc expression assign
if (x = 5) { ... }             // equality test, never mutates x
while ((line := read_line()) <> null) { ... }
if ((bp := getblk(dev, blkno)).b_flags & B_ERROR <> 0) { ... }
x := y := z := 0;              // x := (y := (z := 0))
total := (n := calculate()) * 2;
```

### 20. Compound Assignment Mini-Folds and the `/=` vs. `<>` Collision
```c
// Standard C: single RHS only; no pow-assign; != for not-equal
x /= 2;
if (x != 2) { ... }
total += subtotal; total += tax; total += shipping;
x = c4_powi(x, n);             /* no ^= exponent-assign in C */
```
```c4
// C4: `/=` is divide-assign; `<>` is not-equal; multi-arg folds
x /= 2;                        // x := x / 2
if (x <> 2) { ... }            // inequality (Unicode: ≠)
a[f()] += 1;                   // calls f() ONCE
x += a, b, c;                  // x := fold(+, x, a, b, c)
crc #= b0, b1, b2, b3;        // crc := fold(#, crc, b0..b3)
x ^= n;                        // x := c4_powi(x, n)
```

### 21. Subtraction Inheriting Overflow From Addition (`5 - 7`)
```c
// Standard C: uint8_t wraps, while signed int8_t trap is manual
uint8_t a = 5, b = a - 7;     /* 254 (unsigned wraps mod 256) */
int8_t  c = -128, d = c - 1;  /* integer promotion / UB trap */
```
```c4
// C4: subtraction inherits + policy cleanly via x + (-y)
let a u8 wrap := 5;
let b u8 wrap := a - 7;       // 5 + 249 = 254 (mod 256)
let c u8 trap := 5;
let d u8 trap := c - 7;       // traps on same + overflow rule
```

### 22. Refusing Silent Lvalue Regrouping (`1 + x = 1` in PARI/GP)
```c
// Standard C: compile error (PARI/GP parses as 1 + (x = 1)!)
1 + x = 1;            /* error: lvalue needed on left */
```
```c4
// C4: hard compile error (no silent lvalue regrouping ever!)
1 + x := 1;           // compile error: `1 + x` not assignable
```

### 23. Whitespace Token Separation and Banning V6 `=op`
```c
// Research Unix V6 (and mixed V7 rx2.c and malloc.c):
bp->m_addr =+ size;   // V6: += size;  V7/ANSI: = (+size) (BUG!)
nerror =- 2;          // V6: -= 2;     V7/ANSI: = (-2)    (BUG!)
// Standard C: - -x is two unary -, while --x is pre-decrement.
```
```c4
// C4: V6 =op is syntax error; whitespace separates tokens
x =- 4;               // ERROR (write `x -= 4` / `x := -4`)
- -x                  // two unary `-` tokens (never `--x`!)
x - 3                 // binary subtraction (identical to `x-3`)
```

### 24. Why No-Precedence Languages Fail Human Eyeballs
```c
// Standard C: honors grade-school BEDMAS on + and *
int a = 2 * 3 + 4;    // (2 * 3) + 4 = 10
int b = 2 + 3 * 4;    // 2 + (3 * 4) = 14
// (APL gives 14 for first; Smalltalk gives 20 for second!)
```
```c4
// C4: preserves universal BEDMAS, then extends it monotonically
2 * 3 + 4             // (2 * 3) + 4 = 10
2 + 3 * 4             // 2 + (3 * 4) = 14
```

Every one of these twenty-four cases follows the exact same shape: a reading in C (or another mainstream language) that shocks a human reader, a C4 reading that matches high school math and hardware reality on sight, and one underlying structural rule that produces it without ad-hoc exceptions.

## §4.12 — External Validation: PARI/GP and The Bracketizer

Across all 196 ordered binary operator pairs, exactly 61 pairs diverge between C and C4 (22 from reclaiming `^` alone). Independently, the mathematical language **PARI/GP** reached several of the same calls: lifting `<<`/`>>` above `+`, making `^` right-associative, making assignment an expression, and pairing `<>` with `/=`. C4 pushes the cleanup all the way through by forbidding GP's silent lvalue regrouping, binding unary `-` tightly, placing bitwise operators above comparison, ordering `and > xor > or`, chaining comparisons, and encoding integer overflow honestly.

To test the ladder against real-world code rather than opinion, the C4 project designed **The Bracketizer**: a concrete-syntax-tree (CST, a parse tree preserving every parenthesis and comment) tool that fully parenthesizes real C corpora (starting with Research Unix V4 through V7) under both C's table and C4's table, counting redundant parentheses (every place a human wrote parentheses the grammar did not require is a place where the grammar disagreed with the human's mental model) and surfacing every expression where the two tables disagree. Sampling those disagreements turns "this reads better" from an aesthetic claim into a measurement.

**Where the rest comes from.** The sections above name the sources of the ladder. A few other choices have these relatives.

| C4 choice | Elsewhere |
|---|---|
| `and`, `or`, `not` as words, `not` binding tight | Pascal, which the tight `not` follows |
| Chained comparisons | BCPL and Python chain them too |
| Assignment yields a value, `op=` | C |
| `¬`, `≤`, `≥`, `≠`, `←` | the symbols of mathematics and printed algorithms |
| Several operands after `op=` | Lisp's `+` takes any number of arguments too |

<!-- web-nav-bot -->
---

[← Chapter 3 — Representation in the Type: The Five Axes](03-representation.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 5 — Syntax Niceties That Pay Rent →](05-syntax-niceties.html)
<!-- /web-nav-bot -->
