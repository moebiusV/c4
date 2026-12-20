<!-- web-nav-top -->
[← Chapter 12 — Constant Databases, Trees and Random Numbers](12-cdb-trees-random.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 14 — Converting Between Numbers →](14-conversions.html)

---
<!-- /web-nav-top -->

# Chapter 13 — The Math Library

*The rule: always in reach, never a burden.*

## §13.1 — On by Default

C makes you include `math.h` and, on many systems, link `-lm`, an economy from machines with very little memory. In C4 the math functions need no import and no flag. They cost nothing until called: a program that uses `gcd` links `gcd`.

## §13.2 — One Name per Function

C has `sin`, `sinf`, `sinl`, and `csin`, `csinf`, `csinl` for complex numbers. C4 has `sin`, and the static type picks the code.

| Type | Functions |
|---|---|
| Integers of any width, and `bignum` | `gcd`, `lcm`, `isqrt`, `iroot`, `ilog`, `powmod`, divisions with a named rounding, bit counts, widening multiply |
| Rational | `floor`, `ceil`, `round`, `frac`, `rationalize` |
| Decimal | `quantize`, `sqrt`, `exp`, `ln`, `log10`, `pow` |
| Floating point | the C23 set |
| Complex and quaternion | `norm`, `arg`, `conj`, `exp`, `log`, `sqrt`, `pow`, `slerp` |
| Matrix and polynomial | `det`, `solve`, `inverse`, `eval` |

```c4
let g := gcd(a, b);            // u256 works as well as u32
let q := div_floor(x, -3);     // the rounding is in the name
```

## §13.3 — Algebras Live in the Library

The language knows how to build an algebra from a shape, a product rule and a list of laws (whether order matters, whether grouping matters). It does not know what a quaternion is. libc4 declares it:

```c4
quaternion : shape [4] product hamilton
```

So `z * w` is sugar for a library function, the optimizer still knows it may not swap the operands, and a program with no quaternions carries no quaternion code. Whether your own code may declare new algebras is an open question.

## §13.4 — Errors and Rounding

C reports a bad argument with a NaN, `errno`, a status flag, or any two of these. In C4 a domain error is a failed refinement and follows the same policy as every other check: trap, clamp, a fallback value, or a result you must examine.

Rounding belongs to the type. There is no `fesetround` and no floating-point environment, so a function cannot inherit a rounding mode from whoever called it.

## §13.5 — Exact Types and Units

Asking for the square root of a decimal or a rational is asking for an approximation, and you must say which `inexact` type you want. Units follow the arithmetic: the square root of an area is a length, and `sin` accepts an angle or a plain number, not metres.

The proposed standard for accuracy, still awaiting decision, is that `f32` and `f64` results are correctly rounded and therefore identical on every machine, with a named `fast` form for those who would rather have speed.

<!-- web-nav-bot -->
---

[← Chapter 12 — Constant Databases, Trees and Random Numbers](12-cdb-trees-random.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 14 — Converting Between Numbers →](14-conversions.html)
<!-- /web-nav-bot -->
