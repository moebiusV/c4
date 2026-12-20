<!-- web-nav-top -->
[← Conclusion: A System You Can See Into](20-conclusion.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../)

---
<!-- /web-nav-top -->

# Quick Reference Card: C4 System Programming

## From C to C4

| C | C4 | Where |
|---|---|---|
| `#include`, header guards | `module`, `import`, `use` | Chapter 2 |
| `volatile`, hope | `atomic`, `shared`, `mmio` on the type | Chapter 2 |
| `int main(int, char **)` | `define main(args [][]u8, env [][]u8) Status` | Chapter 8 |
| `errno` | a `tunion` result and `match` | Chapter 11 |
| `printf` | typed `put` calls on a `Writer` | Chapter 11 |
| `atoi`, `strtol` | `scan_u64` and friends | Chapter 12 |
| `mkstemp`, `rename` | `create_temp`, `commit` | Chapter 13 |
| `time_t` and timeouts | TAI types and deadlines | Chapter 14 |
| `system` | `spawn` with a list of arguments | Chapter 14 |
| `rand` | `random_fill`; `rng_seeded` for tests | Chapter 15 |
| `math.h`, `-lm` | nothing to include or link | Chapter 16 |
| silent conversion | `as` with a named policy | Chapter 17 |
| `-ffreestanding` | `rt(none)` | Chapter 10 |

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
| `c4 build` | build the program (planned) |
| `c4 fmt` | the one layout (planned) |
| `c4 fix` | mechanical changes to old code (planned) |
| `c4 graph writers NAME` | every place a shared variable is changed |
| `c4 graph effects NAME` | what a function can allocate, touch or ask of the kernel |
| `--show-resolved` | the call behind each piece of sugar |

<!-- web-nav-bot -->
---

[← Conclusion: A System You Can See Into](20-conclusion.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../)
<!-- /web-nav-bot -->
