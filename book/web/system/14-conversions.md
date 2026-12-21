<!-- web-nav-top -->
[← Chapter 16 — The Math Library](13-math.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 18 — Porting a C Program →](14a-porting.html)

---
<!-- /web-nav-top -->

# Chapter 17 — Converting Between Numbers

*The problem: C converts silently, and some conversions have no defined result.*

## §17.1 — One Word: as

```c
unsigned char b = 300;     /* 44, quietly */
int i = 3.9;               /* 3 */
int j = 1e20;              /* undefined behavior */
```

A type holds only so much. An 8-bit byte holds 0 to 255, so 300 arrives as 44. In C4 you convert with the word `as`, and a conversion that can lose something says what happens then.

## §17.2 — The Comparison That Is Backwards

C's trouble with conversion is that it happens where nothing is written.

```c
#include <stdio.h>
int main(void)
{
    int      balance = -1;
    unsigned limit   = 100;
    if (balance < limit)
        puts("within limit");
    else
        puts("over limit");      /* this one is printed */
    return 0;
}
```

To compare them C converts `balance` to unsigned, where -1 becomes the largest number there is. Nothing is printed to warn you unless you asked for extra warnings.

```c4
define within(balance i32, limit u32) bool {
    return balance < limit;      // -1 < 100: true
}
```

C4 never silently turns a signed number into an unsigned one. The comparison means what it means in arithmetic.

## §17.3 — Widening and Narrowing

Going to a larger type loses nothing and needs no ceremony. Going to a smaller one names a **policy**:

```c4
type Level is u8 where self in 0..100 else clamp;
let small := big as Level;     // above 100 becomes 100
```

The policies are: stop (`trap`), pin to the nearest limit (`clamp`), use a stated value instead, or `try`, which hands back a result you must examine.

## §17.4 — From Floating Point

Turning 3.9 into a whole number requires a choice: toward zero, down, up, or to the nearest. And NaN needs a stated answer. C4 makes you name both, so no case is left undefined.

## §17.5 — Exact and Inexact

Whole numbers, fractions and decimals are **exact**: they mean precisely what they say. Floating point is **inexact**: it holds the nearest value it can. One tenth is not exactly representable in binary, which is why adding it ten times in floating point does not give one. C4 makes every crossing between the two visible, so money cannot drift into floating point by accident.

## §17.6 — Reading Bytes as a Number

Conversion also arises where numbers come from outside the program. A file or a network message stores a number as bytes in a stated order. A common C reading of it:

```c
#include <stdint.h>
uint32_t length_of(const unsigned char *msg)
{
    return *(const uint32_t *)msg;   /* two assumptions */
}
```

It assumes the bytes are in this processor's order, and that `msg` is at an address divisible by four. The first is wrong on half the machines in the world; the second stops some of them dead. The portable form is four shifts, which everyone writes and some get wrong.

```c4
define length_of(msg [4]u8) u32 {
    return msg as u32 be;    // big end first, any address
}
```

The order is in the type. On a machine where it matches, the compiler loads four bytes; where it does not, it loads and swaps. **From 1979:** you have felt this one, moving tapes between your PDP-11 and anything else.

## §17.7 — Units

Centimetres to metres is a change of scale, done with the type's rounding rule. Metres to seconds is not a conversion at all and does not compile. The units exist only while compiling and leave no trace in the program.

## §17.8 — The Byte-Order and Conversion Family

C gathers its conversions in odd corners: `htonl` and its kin with the networking headers, `lround` in `math.h`, the widest-integer routines in `inttypes.h`. They are one job, turning a value of one type into another, and in C4 they are one word, `as`.

| C | C4 | What the types change |
|---|---|---|
| `htons`, `htonl`, `ntohs`, `ntohl` | `u16 be`, `u32 be` | order is in the type, so it cannot be forgotten or applied twice |
| `lround`, `llround`, `lrint` | `x as i32` with a named rounding | out of range and NaN need a stated answer |
| `strtoimax`, `imaxabs`, `imaxdiv` | `scan`, `abs`, `divmod` | one name for every width |

## §17.9 — Moving Over

```c
uint32_t len = ntohl(*(uint32_t *)msg);
int pct = (int)(ratio * 100.0);
```

```c4
let len u32 := msg[0...4] as u32 be;
type Pct is i32 where self in 0..100 else clamp;
let pct := (ratio * 100.0) as Pct;
```

**Watch for:**

- Turn on C's conversion warnings before porting: each one marks a place that will need a policy.
- Where C wrapped on purpose, say `wrap`.

**Where these come from.**

| Here | The precedent |
|---|---|
| signed and unsigned compared by their true values | a parallel: C++20's `std::cmp_less` |
| exact and inexact | Scheme |
| scale in a decimal's type | Ada's fixed-point types and COBOL's `PICTURE` |
| units | F# |
| byte order in the type | it takes the place of djb's `uint32_unpack_big` and its kin |

<!-- web-nav-bot -->
---

[← Chapter 16 — The Math Library](13-math.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 18 — Porting a C Program →](14a-porting.html)
<!-- /web-nav-bot -->
