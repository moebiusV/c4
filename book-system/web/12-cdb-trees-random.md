<!-- web-nav-top -->
[← Chapter 11 — Time, Events, Signals and Processes](11-time-processes.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 13 — The Math Library →](13-math.html)

---
<!-- /web-nav-top -->

# Chapter 12 — Constant Databases, Trees and Random Numbers

## §12.1 — cdb

A **cdb** (constant database) is djb's read-only key and value file: built once, replaced whole, looked up in a couple of disk reads. It suits configuration, routing tables and dictionaries. Replacing it is the temporary-file recipe of Chapter 10, so readers see the old file or the new one and never a mixture.

Its offsets are 32 bits, in djb's code and in skalibs, so a database stops at four gigabytes. libc4 writes a 64-bit form and still reads the old one.

```c4
match (db.find(name)) {
    Found(value) => use_it(value),
    Missing      => fall_back(),
    Failed(e)    => report(e),
}
```

## §12.2 — Trees and Sets That Use Indices

skalibs has an AVL tree (a self-balancing search tree) and `genset` (a pool of same-sized slots), both of which refer to elements by **index** rather than by pointer. That suits C4 well: a growable array may move, and an index stays right when a pointer would not. libc4 keeps the design and makes the element type a generic parameter.

## §12.3 — Hashing Under Attack

The cdb hash is a fixed formula, so anyone who can choose keys can choose keys that collide and turn fast lookups into slow ones. In libc4, any table that may be fed by strangers uses a keyed hash, with a key drawn at start.

## §12.4 — Random Numbers

C's `rand` is predictable and shares hidden state. libc4 draws from the kernel's generator. A seeded generator for simulations and tests is a separate type, so the two cannot be confused:

```c4
var key [32]u8;
random_fill(@key);             // from the kernel
var sim Rng := rng_seeded(7);  // repeatable, never for secrets
```

## §12.5 — Knowing the Platform

skalibs probes the system at build time and records what it found, in its `sysdeps` files. In C4 the same facts are compile-time constants, so a branch on an absent system call is removed entirely, with its symbol.

<!-- web-nav-bot -->
---

[← Chapter 11 — Time, Events, Signals and Processes](11-time-processes.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 13 — The Math Library →](13-math.html)
<!-- /web-nav-bot -->
