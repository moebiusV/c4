<!-- web-nav-top -->
[← Chapter 13 — The Network](11-network.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 15 — The Rest of C's Library →](12a-c-rest.html)

---
<!-- /web-nav-top -->

# Chapter 14 — Constant Databases, Trees and Random Numbers

## §14.1 — Looking Up a Name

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

## §14.2 — cdb

A **database**, at its simplest, stores values and finds them by **key**, as a telephone book finds numbers by name. Bernstein's **cdb** (constant database) is a file built once and then only read. A lookup takes about two visits to the disk however large it is. To change it you build a new one and put it in place with the recipe of Chapter 6, so readers see the old file or the new, never half of each.

```c4
match (db.find(name)) {
    Found(value) => use_it(value),
    Missing      => fall_back(),
    Failed(e)    => report(e),
}
```

Positions inside a cdb are 32-bit numbers, both in Bernstein's code and in skalibs, so a file stops at four gigabytes. That was more than all the disks in your building. It is now less than a film. libc4 writes a 64-bit form and reads the old one.

## §14.3 — Red-Black Trees, for Data That Changes

libc4 comes with its data structures ready, and two of them answer most questions. **If the data never changes, use cdb. If it might change, use a red-black tree.**

A **search tree** keeps items in order: smaller keys down the left of each node, larger down the right, so each step throws away a whole side. Fed keys that arrive already sorted, a plain search tree grows into one long line, no better than the array you started with. A **red-black tree** (Bayer's idea of 1972, given its colours in 1978) paints each node red or black and keeps four rules:

1. every node is red or black;
2. the top node is black;
3. a red node has no red child;
4. every path from the top down to an empty place passes the same number of black nodes.

By rules 3 and 4 no path can be more than twice as long as another. So the tree cannot go lopsided, whatever order the keys arrive in. What that buys you:

- **A promise, not an average.** Finding, adding and removing each take a few steps even in the worst case. Among a million items, no search visits more than 40.
- **Cheap changes.** After an addition at most two **rotations** (a local swap of parent and child that keeps the order) put things right; after a removal, at most three. The rest is repainting.
- **Order, free.** Walk the tree and the keys come out sorted. Ask for the first, the last, the next one, everything from "a" to "c", or the nearest key at or above the one you have. A hash table answers none of these.
- **No bad days.** There is no moment when the whole table is rebuilt while your program waits, and a stranger who chooses the keys cannot make it slow.
- **Small cost.** Each node needs one extra bit, its colour.

The older AVL tree (1962, so you may have met it) is balanced more tightly and searches a little faster, but one removal can make it rotate all the way up. For data that changes, red-black is the better bargain. It has earned its living: the Linux scheduler keeps waiting tasks in one, and the ordered map in most C++ libraries is one.

```c4
services.insert("ssh", 22);
services.insert("smtp", 25);
match (services.find(name)) {
    Found(v)  => use_port(v),
    Missing   => fall_back(),
    Failed(e) => report(e),
}
services.remove("smtp");
```

C has had a tree in its library for years, `tsearch`, and in the GNU library it is a red-black tree. It hands you back `void *`, trusts your comparison function with more of them, and few people know it is there.

libc4's trees refer to items by their **index**, their number in a list, rather than by memory address, as skalibs does with its trees. A list that grows may move in memory, and an index stays correct where an address would not.

## §14.4 — A Comparison That Lies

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

## §14.5 — A Sort That Cannot Be Stalled

A good sort of `n` items makes about `n log n` comparisons, and textbooks stop there. They count comparisons as if each cost the same. Comparing two numbers does. Comparing two strings costs as much as the stretch they have in common, and two long equal strings are read from end to end every time they meet.

In December 2026 Tomek Czajka published files of 100 megabytes that look perfectly ordinary and that the standard C++ sort takes **four hours** to put in order, where a random file of the same size takes six seconds. Rust's took over an hour. A few very long strings had been placed where the algorithm would compare them with each other over and over. A server that sorts what strangers send it can be stopped that way.

That was C++ and Rust. C's `qsort`, in the GNU library, is already a **merge sort**: it builds sorted runs and combines them two at a time. Each comparison sends one of the two strings out, and reads no further than that string's end, so the whole sort reads at most about the size of your data times `log n`. There is nothing to reinvent. (The C standard itself promises nothing, and the GNU one drops to another method if it cannot get memory.)

What libc4 adds is its strings. A C4 string carries its **length**, so no one hunts for a terminating zero, a comparison knows before it starts how far it may go and can take the bytes several at a time, and the size of the whole job is a simple sum. And C4 takes no memory behind your back, so you say where the merge sort's working room comes from. There is no quiet fallback:

```c4
sort(names, in arena(a));    // strings, with room to merge
sort(numbers);               // fixed-size keys: in place
```

The merge sort also keeps equal items in their original order, which C's `qsort` does not promise.

## §14.6 — Hashing Under Attack

A **hash** turns a key into a number that says where to look. If the recipe is public, someone can choose thousands of keys that all land in one place, and your quick lookup becomes a slow crawl. Where keys come from strangers, libc4 mixes a secret chosen at startup into the recipe.

## §14.7 — Random Numbers

C's `rand` is a short arithmetic recipe: predictable, and shared by the whole program. libc4 asks the kernel, which gathers genuine unpredictability from the hardware. Repeatable sequences, wanted for simulations and tests, are a different type, so the two cannot be confused:

```c4
var key [32]u8 := 0;
random_fill(@key);             // unpredictable, from the kernel
var sim Rng := rng_seeded(7);  // repeatable, never for secrets
```

## §14.8 — Knowing the Machine

skalibs discovers, when it is built, what the system it is on can do. In C4 those answers are constants known while compiling, so code for a facility your system lacks is removed entirely.

## §14.9 — The Searching, Sorting and Chance Families

`stdlib.h` and `search.h` hold a small set of general tools: sort an array, search it, keep a table or a tree, make up numbers. Being general in C means being passed `void *`, an element size and a comparison function, and trusting that all three agree.

With generics the element type is known, so the agreement is checked. Some of these routines also keep one hidden table or one hidden seed for the whole program; in C4 each is a value you hold.

| C | C4 | What the types change |
|---|---|---|
| `qsort` | `sort` | typed comparison over a slice; equal strings keep their order |
| `bsearch` | `find_sorted` | answers found, or where it would go; no `NULL` |
| `lfind`, `lsearch` | `find` | works on any slice |
| `hsearch`, `hcreate` | keyed hash tables | as many tables as you like, not one hidden one |
| `tsearch`, `tfind`, `tdelete`, `twalk` | red-black trees | typed keys and values |
| `rand`, `srand`, `random` | `random_fill`, `Rng` | secrets and repeatable sequences are different types |

## §14.10 — Moving Over

```c
qsort(v, n, sizeof *v, by_value);
int *p = bsearch(&key, v, n, sizeof *v, by_value);
```

```c4
sort(v, by_value);
match (find_sorted(v, key)) {
    Found(i)  => use_at(i),
    Absent(i) => insert_at(i),
}
```

**Watch for:**

- A C comparison returns negative, zero or positive; C4's says whether the first comes before the second.
- A comparison that looked at global variables needs those values passed to it.
- Tests that expect the sequence `rand` gives for a seed need that generator kept, or new expected values.

**Where these come from.**

| Here | The precedent |
|---|---|
| `cdb` | djb; the 64-bit form is C4's |
| red-black trees | Bayer, then Guibas and Sedgewick, who gave them their colours |
| trees that link by index | skalibs' `genset` and its trees |
| a secret key in the hash | a parallel: Python and Perl seed their hashes too |
| secure and repeatable random numbers kept apart | a parallel: Go's `crypto/rand` and `math/rand` |
| `find_sorted` answering where a missing item would go | a parallel: Rust's `binary_search` |
| facts about the system, known while compiling | skalibs' `sysdeps` |

<!-- web-nav-bot -->
---

[← Chapter 13 — The Network](11-network.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 15 — The Rest of C's Library →](12a-c-rest.html)
<!-- /web-nav-bot -->
