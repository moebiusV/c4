<!-- web-nav-top -->
[← Chapter 13 — Constant Databases, Trees and Random Numbers](13-cdb-trees-random.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 15 — Converting Between Numbers →](15-conversions.html)

---
<!-- /web-nav-top -->

# Chapter 14 — The Math Library

*The rule: always within reach, never a burden.*

## §14.1 — On by Default

In C you include `math.h` and, on many systems, add `-lm` to the command, a saving from machines where an unused sine routine mattered. (You remember.) In C4 the math functions need no include and no option. They still cost nothing until called: a program that uses `gcd` contains `gcd`.

## §14.2 — One Name per Function

C has `sin`, `sinf` and `sinl` for three sizes of floating point, and `csin`, `csinf` and `csinl` for **complex numbers** (numbers with a real and an imaginary part). C4 has `sin`, and the type of the argument picks the code.

| Kind of number | Some of the functions |
|---|---|
| Whole numbers of any width, and `bignum` (no size limit) | `gcd`, `lcm`, `isqrt`, `iroot`, `ilog`, `powmod`, division with a named rounding, bit counts |
| Rational (exact fractions) | `floor`, `ceil`, `round`, `frac`, `rationalize` |
| Decimal (exact base ten) | `quantize`, `sqrt`, `exp`, `ln`, `log10`, `pow` |
| Floating point | everything in the newest C standard |
| Complex and quaternion | `norm`, `arg`, `conj`, `exp`, `log`, `sqrt`, `pow`, `slerp` |
| Matrix and polynomial | `det`, `solve`, `inverse`, `eval` |

```c4
let g := gcd(a, b);            // u256 works as well as u32
let q := div_floor(x, -3);     // the rounding is in the name
```

## §14.3 — Algebras Live in the Library

An **algebra** here means a kind of number with its own rule for multiplying. The language knows how to build one from a shape, a product rule and a list of laws (does order matter, does grouping matter). It does not know what a quaternion is. libc4 tells it:

```c4
quaternion : shape [4] product hamilton
```

So `z * w` is sugar for a library function, the optimizer (the part of the compiler that rearranges code to run faster) still knows it may not swap the two, and a program without quaternions carries no quaternion code. Whether your own programs may declare algebras is still to be decided.

## §14.4 — Errors and Rounding

What is the square root of minus one, in ordinary floating point? C answers with **NaN** ("not a number", a special value that spreads through later sums), and perhaps with `errno`. C4 treats it as a failed check, handled like any other: stop, substitute a value, or hand back a result you must examine.

**Rounding** (what to do when the exact answer does not fit) belongs to the type, so a function cannot inherit a rounding setting from whoever called it.

## §14.5 — Exact Numbers and Units

The square root of an exact 2 is not exact, so you must say which approximate type you want. **Units** follow the arithmetic: the square root of an area is a length, and `sin` accepts an angle or a plain number, not metres.

The proposal, not yet decided, is that floating-point results are correctly rounded and therefore identical on every machine, with a named `fast` form for those who prefer speed.

<!-- web-nav-bot -->
---

[← Chapter 13 — Constant Databases, Trees and Random Numbers](13-cdb-trees-random.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 15 — Converting Between Numbers →](15-conversions.html)
<!-- /web-nav-bot -->
