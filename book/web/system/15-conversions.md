<!-- web-nav-top -->
[← Chapter 14 — The Math Library](14-math.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 16 — Lineage: djb, skalibs, and What Changed →](16-lineage.html)

---
<!-- /web-nav-top -->

# Chapter 15 — Converting Between Numbers

*The problem: C converts silently, and some conversions have no defined result.*

## §15.1 — One Word: as

```c
unsigned char b = 300;     /* 44, quietly */
int i = 3.9;               /* 3 */
int j = 1e20;              /* undefined behavior */
```

A type holds only so much. An 8-bit byte holds 0 to 255, so 300 arrives as 44. In C4 you convert with the word `as`, and a conversion that can lose something says what happens then.

## §15.2 — Widening and Narrowing

Going to a larger type loses nothing and needs no ceremony. Going to a smaller one names a **policy**:

```c4
type Level is u8 where self in 0..100 else clamp;
let small := big as Level;     // above 100 becomes 100
```

The policies are: stop (`trap`), pin to the nearest limit (`clamp`), use a stated value instead, or `try`, which hands back a result you must examine.

## §15.3 — From Floating Point

Turning 3.9 into a whole number requires a choice: toward zero, down, up, or to the nearest. And NaN needs a stated answer. C4 makes you name both, so no case is left undefined.

## §15.4 — Exact and Inexact

Whole numbers, fractions and decimals are **exact**: they mean precisely what they say. Floating point is **inexact**: it holds the nearest value it can. One tenth is not exactly representable in binary, which is why adding it ten times in floating point does not give one. C4 makes every crossing between the two visible, so money cannot drift into floating point by accident.

## §15.5 — Units

Centimetres to metres is a change of scale, done with the type's rounding rule. Metres to seconds is not a conversion at all and does not compile. The units exist only while compiling and leave no trace in the program.

<!-- web-nav-bot -->
---

[← Chapter 14 — The Math Library](14-math.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 16 — Lineage: djb, skalibs, and What Changed →](16-lineage.html)
<!-- /web-nav-bot -->
