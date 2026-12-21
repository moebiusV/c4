<!-- web-nav-top -->
[← Conclusion: A System You Can See Into](27-conclusion.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../)

---
<!-- /web-nav-top -->

# Quick Reference Card: C4 on POSIX

## From C to C4

| C | C4 | Where |
|---|---|---|
| `#include`, header guards | `module`, `import`, `use` | Volume 1 |
| `volatile`, hope | `atomic`, `shared`, `mmio` on the type | Volume 1 |
| `int main(int, char **)` | `define main(args [][]u8, env [][]u8) Status` | Chapter 21 |
| `errno` | a `tunion` result and `match` | Chapter 2 |
| `printf` | `printf`, its codes checked against the arguments | Chapter 2, Chapter 3 |
| `atoi`, `strtol` | `scan_u64` and friends | Chapter 3 |
| `mkstemp`, `rename` | `create_temp`, `commit` | Chapter 6 |
| `time_t` and timeouts | TAI types and deadlines | Chapter 9 |
| `system` | `spawn` with a list of arguments | Chapter 11 |
| `rand` | `random_fill`; `rng_seeded` for tests | Chapter 14 |
| `math.h`, `-lm` | nothing to include or link | Chapter 16 |
| silent conversion | `as` with a named policy | Chapter 17 |
| `-ffreestanding` | `rt(none)` | Chapter 23 |

## Profiles

| Profile | You get |
|---|---|
| `rt(none)` | your own symbols and nothing else |
| `rt(c4rt)` | the compiler's helpers |
| `rt(c4)` | C4's startup, helpers and library |
| `rt(c)` | all of C4 beside all of C |

## Tools

| Command | Answers |
|---|---|
| `c4 explain fn NAME` | registers, layout, and every routine the function calls |
| `c4 explain link PROG` | why each routine is in the program |
| `c4 abi-diff OLD NEW` | what clients must edit or recompile |
| `c4 translate` | turn C of any age into C4 |
| `c4 build` | build the program |
| `c4 fmt` | the one layout, and lint |
| `c4 fix` | mechanical changes to old code |
| `c4 graph writers NAME` | every place a shared variable is changed |
| `c4 graph effects NAME` | what a function can allocate, touch or ask of the kernel |
| `--show-resolved` | the call behind each piece of sugar |

<!-- web-nav-bot -->
---

[← Conclusion: A System You Can See Into](27-conclusion.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../)
<!-- /web-nav-bot -->
