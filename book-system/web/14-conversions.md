<!-- web-nav-top -->
[← Chapter 13 — The Math Library](13-math.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 15 — Lineage: djb, skalibs, and What Changed →](15-lineage.html)

---
<!-- /web-nav-top -->

# Chapter 14 — Converting Between Numbers

*The problem: C converts silently, and some of the conversions are undefined.*

## §14.1 — One Word: as

```c
/* Standard C */
uint8_t  b = 300;           /* 44, quietly */
int      i = 3.9;           /* 3 */
int      j = 1e20;          /* undefined behavior */
int      k = NAN;           /* undefined behavior */
```

C4 converts with `as`, and a conversion that can lose something says what happens then.

## §14.2 — Widening and Narrowing

Where every value of the source fits the destination, nothing needs saying. Otherwise the destination type names a policy:

```c4
type Level is u8 where self in 0..100 else clamp;
let small := big as Level;
```

The policies are `trap`, `clamp`, a fallback value, or `try`, which gives back a result you must match.

## §14.3 — From Floating Point

A conversion from floating point to an integer names two more things: how to round (toward zero, down, up, to nearest even) and what a NaN becomes. There is no undefined case left.

## §14.4 — Exact and Inexact

Integers, rationals and decimals are **exact**: they mean precisely what they say. Floating point is **inexact**: it is the nearest available value. Crossing from one side to the other is written down, so money cannot drift into binary floating point by accident. Decimal to binary and back is correctly rounded.

## §14.5 — Units

A change of scale, such as centimetres to metres, is a rescale with the type's rounding mode. A change of dimension, metres to seconds, is not a conversion and does not compile. The units themselves leave no trace in the program.

<!-- web-nav-bot -->
---

[← Chapter 13 — The Math Library](13-math.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 15 — Lineage: djb, skalibs, and What Changed →](15-lineage.html)
<!-- /web-nav-bot -->
