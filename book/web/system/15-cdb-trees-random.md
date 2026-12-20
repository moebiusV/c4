<!-- web-nav-top -->
[← Chapter 14 — Time, Events, Signals and Processes](14-time-processes.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 16 — The Math Library →](16-math.html)

---
<!-- /web-nav-top -->

# Chapter 15 — Constant Databases, Trees and Random Numbers

## §15.1 — Looking Up a Name

The beginner's table is an array searched from the start:

```c
#include <string.h>
struct entry { const char *name; int port; };
static const struct entry table[] = {
    { "ssh", 22 }, { "smtp", 25 }, { "http", 80 },
};
int lookup(const char *name)
{
    for (size_t i = 0; i < sizeof table / sizeof *table; i++)
        if (strcmp(table[i].name, name) == 0)
            return table[i].port;
    return -1;
}
```

For three entries this is the right answer. For three hundred thousand it is not, and for data that changes without rebuilding the program it cannot be.

```c4
match (services.find(name)) {
    Found(v)  => use_port(v),
    Missing   => fall_back(),
    Failed(e) => report(e),
}
```

The C function uses `-1` to mean "not there", so a table that could ever hold -1 cannot use it. The C4 result says "missing" in a way no stored value can be confused with.

## §15.2 — cdb

A **database**, at its simplest, stores values and finds them by **key**, as a telephone book finds numbers by name. Bernstein's **cdb** (constant database) is a file built once and then only read. A lookup takes about two visits to the disk however large it is. To change it you build a new one and put it in place with the recipe of Chapter 13, so readers see the old file or the new, never half of each.

```c4
match (db.find(name)) {
    Found(value) => use_it(value),
    Missing      => fall_back(),
    Failed(e)    => report(e),
}
```

Positions inside a cdb are 32-bit numbers, both in Bernstein's code and in skalibs, so a file stops at four gigabytes. That was more than all the disks in your building. It is now less than a film. libc4 writes a 64-bit form and reads the old one.

## §15.3 — Trees That Use Numbers, Not Pointers

A **search tree** keeps items in order so that any one is found in a few steps; an **AVL tree** (1962, so you may have met it) keeps itself balanced. skalibs refers to items by their **index**, their number in a list, rather than by memory address. That suits C4: a list that grows may move in memory, and an index stays correct where an address would not.

## §15.4 — A Comparison That Lies

Trees keep items in order, so something must say what the order is. The C library's `qsort` asks you for a function saying which of two items comes first. This one is in a great many programs:

```c
int by_value(const void *a, const void *b)
{
    return *(const int *)a - *(const int *)b;   /* overflows */
}
```

For two billion and minus two billion the difference does not fit in an `int`, the sign comes out wrong, and the sort produces disorder. The `void *` arguments also mean that passing this function an array of `double` compiles without complaint.

```c4
define by_value(a i32, b i32) bool {
    return a < b;
}

define order(xs @[]i32) {
    sort(xs, by_value);
}
```

The comparison is typed, so it cannot be handed the wrong array, and it compares where the C one subtracts. Because `sort` is generic, the compiler can also place `by_value` inside the sorting loop instead of calling it through a pointer.

## §15.5 — Hashing Under Attack

A **hash** turns a key into a number that says where to look. If the recipe is public, someone can choose thousands of keys that all land in one place, and your quick lookup becomes a slow crawl. Where keys come from strangers, libc4 mixes a secret chosen at startup into the recipe.

## §15.6 — Random Numbers

C's `rand` is a short arithmetic recipe: predictable, and shared by the whole program. libc4 asks the kernel, which gathers genuine unpredictability from the hardware. Repeatable sequences, wanted for simulations and tests, are a different type, so the two cannot be confused:

```c4
var key [32]u8 := 0;
random_fill(@key);             // unpredictable, from the kernel
var sim Rng := rng_seeded(7);  // repeatable, never for secrets
```

## §15.7 — Knowing the Machine

skalibs discovers, when it is built, what the system it is on can do. In C4 those answers are constants known while compiling, so code for a facility your system lacks is removed entirely.

<!-- web-nav-bot -->
---

[← Chapter 14 — Time, Events, Signals and Processes](14-time-processes.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 16 — The Math Library →](16-math.html)
<!-- /web-nav-bot -->
