<!-- web-nav-top -->
[← Chapter 15 — The Rest of C's Library](12a-c-rest.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 17 — Converting Between Numbers →](14-conversions.html)

---
<!-- /web-nav-top -->

# Chapter 16 — The Math Library

*The rule: always within reach, never a burden.*

## §16.1 — On by Default

In C you include `math.h` and, on many systems, add `-lm` to the command, a saving from machines where an unused sine routine mattered. (You remember.) In C4 the math functions need no include and no option. They still cost nothing until called: a program that uses `gcd` contains `gcd`.

## §16.2 — One Name per Function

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

## §16.3 — Greatest Common Divisor, Once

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

## §16.4 — The Corners of Whole Numbers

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

## §16.5 — Rotating a Vector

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

## §16.6 — Algebras Live in the Library

An **algebra** here means a kind of number with its own rule for multiplying. The language knows how to build one from a shape, a product rule and a list of laws (does order matter, does grouping matter). It does not know what a quaternion is. libc4 tells it:

```c4
quaternion : shape [4] product hamilton
```

So `z * w` is sugar for a library function, the optimizer (the part of the compiler that rearranges code to run faster) still knows it may not swap the two, and a program without quaternions carries no quaternion code.

## §16.7 — Errors and Rounding

What is the square root of minus one, in ordinary floating point? C answers with **NaN** ("not a number", a special value that spreads through later sums), and perhaps with `errno`. C4 treats it as a failed check, handled like any other: stop, substitute a value, or hand back a result you must examine.

**Rounding** (what to do when the exact answer does not fit) belongs to the type, so a function cannot inherit a rounding setting from whoever called it.

## §16.8 — Exact Numbers and Units

The square root of an exact 2 is not exact, so you must say which approximate type you want. **Units** follow the arithmetic: the square root of an area is a length, and `sin` accepts an angle or a plain number, not metres.

Floating-point results are correctly rounded and therefore identical on every machine, with a named `fast` form for those who prefer speed.

## §16.9 — The Rounding and Remainder Family

Now `math.h`, family by family. It names every function three times, once for each size of floating point, and reports trouble through `errno`, a floating-point flag, a special value, or some of these, depending on the system. C4 keeps the familiar names, once each.

This first family takes a number to a nearby one: drop the sign, drop the fraction, find what is left over after dividing. C's integer versions live in `stdlib.h` under other names, and its many ways of rounding differ in ways few people can recite. C4 has one name for each job and takes the rounding from the name or the type.

| C | C4 | What the types change |
|---|---|---|
| `abs`, `labs`, `fabs` | `abs` | an integer result is unsigned, so the smallest number has an answer |
| `div`, `ldiv`, `fmod` | `%`, `divmod`, `div_floor`, `div_euclid` | the rounding of a quotient is in the name |
| `remainder`, `remquo` | `remainder`, `remquo` | two results come back as two results |
| `fmin`, `fmax`, `fdim` | `min`, `max`, `dim` | any ordered type; both sides must have the same unit |
| `fma` | `fma` | units multiply, then must match the thing added |
| `floor`, `ceil`, `trunc`, `round` | the same | exact on `decimal` and `rational` |
| `rint`, `nearbyint` | `quantize` | rounds by the type's rule, not by a hidden setting |

## §16.10 — The Power and Logarithm Family

Roots, powers, exponentials and logarithms are where `math.h` meets numbers it has no answer for: the root of a negative, the logarithm of zero, a result too large to hold. C answers with NaN or infinity and lets the program carry on. C4 lets you state the condition where the number arrives, and checks units besides.

| C | C4 | What the types change |
|---|---|---|
| `sqrt` | `sqrt`, `isqrt` | halves the unit: the root of an area is a length |
| `cbrt` | `cbrt`, `iroot` | divides the unit by three |
| `hypot` | `hypot` | both sides in one unit, result in it |
| `pow` | `pow`, `powmod` | whole powers of exact numbers stay exact |
| `exp`, `exp2`, `expm1` | the same | argument must be a plain number |
| `log`, `log2`, `log10`, `log1p` | `ln`, `log2`, `log10`, `log1p` | plain numbers only; the integer form is `ilog` |

```c4
type Area is f64 where self >= 0.0 else trap;

define side(area Area) f64 {
    return sqrt(area);
}
```

Where C would hand back NaN and carry on, the condition is checked once, at the door.

## §16.11 — The Trigonometric Family

The circular and hyperbolic functions, their inverses, and a few special functions from statistics and physics. In C every angle is a `double` in radians by convention, and nothing stops you passing degrees. In C4 an angle has a unit, so the convention is checked.

| C | C4 | What the types change |
|---|---|---|
| `sin`, `cos`, `tan` | the same | an angle in degrees is converted by its unit, not by you |
| `asin`, `acos`, `atan` | the same | the result is an angle |
| `atan2` | `atan2` | both arguments in one unit, so swapped quantities of different kinds are caught |
| `sinh`, `cosh`, `tanh`, `asinh`, `acosh`, `atanh` | the same | domain is a checked condition |
| `erf`, `erfc`, `tgamma`, `lgamma` | the same | the sign of the gamma function is returned, not left in a global |

## §16.12 — The Floating-Point Workshop

A floating-point number is a sign, a fraction and a power of two. One family of routines takes it apart, puts it together and asks what sort it is. Another, `fenv.h`, changes how all arithmetic behaves and records what went wrong, in settings that every part of the program shares. C4 keeps the first and replaces the second with types.

| C | C4 | What the types change |
|---|---|---|
| `frexp`, `ldexp`, `scalbn`, `ilogb`, `logb` | `split`, `scale2`, `exponent` | two results, no pointer to fill |
| `modf` | `modf` | returns both parts |
| `nextafter`, `nexttoward` | `next_toward` | both arguments the same width |
| `copysign`, `signbit` | the same | no surprises from suffixes |
| `isnan`, `isinf`, `isfinite`, `isnormal`, `fpclassify` | `match (classify(x))` | the cases are listed and all must be handled |
| `fesetround`, `fegetround`, `feclearexcept`, `fetestexcept` | none | rounding is part of the type; failure is part of the result |

## §16.13 — The Complex Family and Bit Arithmetic

`complex.h` repeats much of `math.h` with a `c` in front. The newest C adds headers for counting bits and for arithmetic that reports overflow. All are cases of one name per type of number, which C4 does not need: the argument's type picks the code.

| C | C4 | What the types change |
|---|---|---|
| `creal`, `cimag` | `z.re`, `z.im` | fields |
| `cabs`, `carg`, `conj`, `cproj` | `norm`, `arg`, `conj`, `proj` | also on quaternions where it makes sense |
| `csqrt`, `cexp`, `clog`, `cpow` | `sqrt`, `exp`, `ln`, `pow` | one name; the root of -1 is an answer here |
| `csin`, `ccos`, `ctan`, `casin`, `cacos`, `catan` | `sin` and friends | the argument picks the code |
| `stdc_count_ones`, `stdc_leading_zeros`, `ckd_add`, `ckd_mul` | `count_ones`, `leading_zeros`, `try` | any width; overflow policy is on the type |

## §16.14 — Moving Over

```c
errno = 0;
double r = sqrt(x);
if (errno == EDOM) r = 0.0;       /* does your libm set it? */
```

```c4
var r f64 := 0.0;
if (x >= 0.0) { r := sqrt(x); }
```

**Watch for:**

- A NaN that used to flow through a calculation now stops at the first check. That is where the bug was.
- Code that called `fesetround` states its rounding in the types instead.
- Results from a fast math library may differ in the last digit. Compare tests within a tolerance.

**Where these come from.**

| Here | The precedent |
|---|---|
| math with no include and no option | names visible from the start, as Ada's `Standard` is |
| one name for every type | Fortran's generic intrinsic functions; C's `tgmath.h` is a step the same way |
| rounding that belongs to the type | a parallel: COBOL's `ROUNDED` names a rounding mode on the statement; C4 moves the choice into the type |
| units that are checked and then erased | F#'s units of measure |
| exact and inexact numbers | Scheme's number tower |
| `div_euclid`, `abs` with an unsigned result | parallels: Rust has `div_euclid` and `unsigned_abs` |
| `midpoint` | a parallel: C++20's `std::midpoint` |

<!-- web-nav-bot -->
---

[← Chapter 15 — The Rest of C's Library](12a-c-rest.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 17 — Converting Between Numbers →](14-conversions.html)
<!-- /web-nav-bot -->
