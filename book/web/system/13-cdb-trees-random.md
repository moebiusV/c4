<!-- web-nav-top -->
[← Chapter 12 — Time, Events, Signals and Processes](12-time-processes.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 14 — The Math Library →](14-math.html)

---
<!-- /web-nav-top -->

# Chapter 13 — Constant Databases, Trees and Random Numbers

## §13.1 — cdb

A **database**, at its simplest, stores values and finds them by **key**, as a telephone book finds numbers by name. Bernstein's **cdb** (constant database) is a file built once and then only read. A lookup takes about two visits to the disk however large it is. To change it you build a new one and put it in place with the recipe of Chapter 11, so readers see the old file or the new, never half of each.

```c4
match (db.find(name)) {
    Found(value) => use_it(value),
    Missing      => fall_back(),
    Failed(e)    => report(e),
}
```

Positions inside a cdb are 32-bit numbers, both in Bernstein's code and in skalibs, so a file stops at four gigabytes. That was more than all the disks in your building. It is now less than a film. libc4 writes a 64-bit form and reads the old one.

## §13.2 — Trees That Use Numbers, Not Pointers

A **search tree** keeps items in order so that any one is found in a few steps; an **AVL tree** (1962, so you may have met it) keeps itself balanced. skalibs refers to items by their **index**, their number in a list, rather than by memory address. That suits C4: a list that grows may move in memory, and an index stays correct where an address would not.

## §13.3 — Hashing Under Attack

A **hash** turns a key into a number that says where to look. If the recipe is public, someone can choose thousands of keys that all land in one place, and your quick lookup becomes a slow crawl. Where keys come from strangers, libc4 mixes a secret chosen at startup into the recipe.

## §13.4 — Random Numbers

C's `rand` is a short arithmetic recipe: predictable, and shared by the whole program. libc4 asks the kernel, which gathers genuine unpredictability from the hardware. Repeatable sequences, wanted for simulations and tests, are a different type, so the two cannot be confused:

```c4
var key [32]u8;
random_fill(@key);             // unpredictable, from the kernel
var sim Rng := rng_seeded(7);  // repeatable, never for secrets
```

## §13.5 — Knowing the Machine

skalibs discovers, when it is built, what the system it is on can do. In C4 those answers are constants known while compiling, so code for a facility your system lacks is removed entirely.

<!-- web-nav-bot -->
---

[← Chapter 12 — Time, Events, Signals and Processes](12-time-processes.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 14 — The Math Library →](14-math.html)
<!-- /web-nav-bot -->
