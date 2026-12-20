<!-- web-nav-top -->
[← Chapter 15 — Lineage: djb, skalibs, and What Changed](15-lineage.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Quick Reference Card: The C4 Programming System →](17-quick-reference.html)

---
<!-- /web-nav-top -->

# Afterword: Open Questions

The four requirements in the introduction are settled, as is the rule that syntax may be sugar over functions. These questions are not.

## The names of the profiles, and the default

`rt(none)`, `rt(c4rt)`, `rt(c4)` and `rt(c)` are working spellings. A hosted program must get one of them without asking. Living with C is the safe choice; C4 alone makes the smaller program.

## How accurate the default math is

The proposal is correctly rounded results, identical everywhere, with a `fast` form. The alternative is to call the platform's math library and accept differences in the last bit.

## How libc4 is built

The proposal is to write it in C4, following djb and skalibs. The alternative, binding to skalibs, arrives sooner and keeps its global state.

## Whether programs may declare algebras

The library declares complex numbers, quaternions and matrices with the language's algebra construct. Letting any program use the construct gives it operator notation for its own types, a controlled form of what C4 otherwise refuses: operator overloading.

## Still being worked out

Some decided things still lack details: the names of the library's calls, which function each piece of sugar stands for, the layer a bare machine supplies under `rt(c4)`, the BSD support for running without libc, and what the library promises on network file systems.

<!-- web-nav-bot -->
---

[← Chapter 15 — Lineage: djb, skalibs, and What Changed](15-lineage.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Quick Reference Card: The C4 Programming System →](17-quick-reference.html)
<!-- /web-nav-bot -->
