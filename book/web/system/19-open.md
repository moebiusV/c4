<!-- web-nav-top -->
[← Chapter 18 — Lineage: djb, skalibs, and What Changed](18-lineage.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Conclusion: A System You Can See Into →](20-conclusion.html)

---
<!-- /web-nav-top -->

# Afterword: Open Questions

The four promises of the introduction are settled, and so is the rule that notation may be sugar over functions. These questions are not.

## The names of the profiles, and the default

`rt(none)`, `rt(c4rt)`, `rt(c4)` and `rt(c)` are working spellings. An everyday program must get one without asking. Living with C is the safe choice; C4 alone makes the smaller program.

## How exact the math is

The proposal is correctly rounded results, the same everywhere, with a `fast` form. The alternative is to use each system's math library and accept differences in the last digit.

## How libc4 is built

The proposal is to write it in C4, following Bernstein and Bercot. Calling skalibs would arrive sooner and keep its global state.

## Whether programs may declare algebras

The library declares complex numbers, quaternions and matrices with the language's algebra construct. Opening that construct to every program gives your own types operator notation, a fenced form of what C4 otherwise refuses: redefining operators.

## The build and format tools

`c4 build`, `c4 fmt` and `c4 fix` are proposals, borrowed from Zig and Go. So is the content of the one layout.

## Details still to come

The names of the library calls, which function each piece of sugar stands for, the layer you write for bare hardware under `rt(c4)`, running without C's library on the BSD systems, and what the library promises on network disks.

<!-- web-nav-bot -->
---

[← Chapter 18 — Lineage: djb, skalibs, and What Changed](18-lineage.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Conclusion: A System You Can See Into →](20-conclusion.html)
<!-- /web-nav-bot -->
