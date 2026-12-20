<!-- web-nav-top -->
[← Afterword: Open Questions](16-open.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../)

---
<!-- /web-nav-top -->

# Quick Reference Card: The C4 Programming System

## From C to C4

| C | C4 | Where |
|---|---|---|
| `int main(int, char **)` | `define main(args [][]u8, env [][]u8) Status` | Chapter 5 |
| `errno` | a `tunion` result and `match` | Chapter 8 |
| `printf` | typed `put` calls on a `Writer` | Chapter 8 |
| `atoi`, `strtol` | `scan_u64` and friends | Chapter 9 |
| `mkstemp`, `rename` | `create_temp`, `commit` | Chapter 10 |
| `time_t` and timeouts | TAI types and deadlines | Chapter 11 |
| `system` | `spawn` with a slice of arguments | Chapter 11 |
| `rand` | `random_fill`; `rng_seeded` for tests | Chapter 12 |
| `math.h`, `-lm` | nothing to include or link | Chapter 13 |
| implicit conversion | `as` with a named policy | Chapter 14 |
| `-ffreestanding` | `rt(none)` | Chapter 7 |

## Profiles

| Profile | You get |
|---|---|
| `rt(none)` | your own symbols and nothing else |
| `rt(c4rt)` | compiler helpers |
| `rt(c4)` | C4 startup, helpers and library |
| `rt(c)` | all of C4 beside all of C |

## Tools

| Command | Answers |
|---|---|
| `c4 explain fn NAME` | registers, layout, and every routine the function calls |
| `c4 explain link PROG` | why each routine is in the program |
| `c4 abi-diff OLD NEW` | what clients must edit or recompile |
| `--show-resolved` | the call behind each piece of sugar |

<!-- web-nav-bot -->
---

[← Afterword: Open Questions](16-open.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../)
<!-- /web-nav-bot -->
