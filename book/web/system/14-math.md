<!-- web-nav-top -->
[← Chapter 13 — Constant Databases, Trees and Random Numbers](13-cdb-trees-random.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 15 — Converting Between Numbers →](15-conversions.html)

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

## §14.3 — Greatest Common Divisor, Once

A first example is one every programmer has written. C has no `gcd`, so it is written again in program after program, once for each size of number:

```c
unsigned gcd_u(unsigned a, unsigned b)
{
    while (b) { unsigned t = a % b; a = b; b = t; }
    return a;
}
unsigned long long gcd_ull(unsigned long long a,
                           unsigned long long b)
{
    while (b) { unsigned long long t = a % b; a = b; b = t; }
    return a;
}
```

The library's version is written once, for any whole-number type:

```c4
define gcd(a T, b T) T where T is integer {
    var x T := a;
    var y T := b;
    while (y <> 0) {
        let t T := x % y;
        x := y;
        y := t;
    }
    return x;
}
```

`where T is integer` is a **generic** definition: the compiler makes a copy for each type you use and no other. The method is Euclid's.

## §14.4 — The Corners of Whole Numbers

Even without a library, whole numbers have their hazards. Some of C's least defined behavior is in its plainest arithmetic.

```c
#include <limits.h>
#include <stdlib.h>
int corners(int x, int y)
{
    int a = abs(x);        /* x == INT_MIN: undefined        */
    int b = x / y;         /* y == 0, or INT_MIN / -1: a trap */
    int c = (x + y) / 2;   /* the sum may overflow           */
    return a + b + c;
}
```

The last line is the famous bug in the textbook binary search, which stood unnoticed in widely used libraries for years, until arrays grew large enough to reach it.

```c4
define corners(x i32, y i32 nowrap where self <> 0) i32 {
    let a u32 := abs(x);          // the result type can hold it
    let b i32 := x / y;           // y cannot be zero
    let c i32 := midpoint(x, y);  // never forms the sum
    return b + c + a as i32;
}
```

## §14.5 — Rotating a Vector

A larger example has four parts to each number. A quaternion is the usual way to turn a direction in space. In C the four parts of a quaternion are a structure, and the multiplication is written out by hand, where one wrong sign is easy to make and hard to find:

```c
struct quat { double w, x, y, z; };
struct quat qmul(struct quat a, struct quat b)
{
    struct quat r = {
        a.w*b.w - a.x*b.x - a.y*b.y - a.z*b.z,
        a.w*b.x + a.x*b.w + a.y*b.z - a.z*b.y,
        a.w*b.y - a.x*b.z + a.y*b.w + a.z*b.x,
        a.w*b.z + a.x*b.y - a.y*b.x + a.z*b.w
    };
    return r;
}
```

```c4
define rotate(q quaternion, v quaternion) quaternion {
    return q * v * conj(q);
}
```

The product rule lives in the library, written and tested once. The order of the factors matters, and the compiler has been told so.

## §14.6 — Algebras Live in the Library

An **algebra** here means a kind of number with its own rule for multiplying. The language knows how to build one from a shape, a product rule and a list of laws (does order matter, does grouping matter). It does not know what a quaternion is. libc4 tells it:

```c4
quaternion : shape [4] product hamilton
```

So `z * w` is sugar for a library function, the optimizer (the part of the compiler that rearranges code to run faster) still knows it may not swap the two, and a program without quaternions carries no quaternion code. Whether your own programs may declare algebras is still to be decided.

## §14.7 — Errors and Rounding

What is the square root of minus one, in ordinary floating point? C answers with **NaN** ("not a number", a special value that spreads through later sums), and perhaps with `errno`. C4 treats it as a failed check, handled like any other: stop, substitute a value, or hand back a result you must examine.

**Rounding** (what to do when the exact answer does not fit) belongs to the type, so a function cannot inherit a rounding setting from whoever called it.

## §14.8 — Exact Numbers and Units

The square root of an exact 2 is not exact, so you must say which approximate type you want. **Units** follow the arithmetic: the square root of an area is a length, and `sin` accepts an angle or a plain number, not metres.

The proposal, not yet decided, is that floating-point results are correctly rounded and therefore identical on every machine, with a named `fast` form for those who prefer speed.

<!-- web-nav-bot -->
---

[← Chapter 13 — Constant Databases, Trees and Random Numbers](13-cdb-trees-random.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 15 — Converting Between Numbers →](15-conversions.html)
<!-- /web-nav-bot -->
