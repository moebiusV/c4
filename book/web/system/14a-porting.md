<!-- web-nav-top -->
[← Chapter 16 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 18 — The ABI: The Interface Travels With the Binary →](15-abi.html)

---
<!-- /web-nav-top -->

# Chapter 17 — Porting a C Program

*The rule: the program keeps working while it moves.*

## §17.1 — One File at a Time

Do not rewrite a working program. Move it. C4 and C call each other and link together, so the program can run, and pass its tests, after every step.

1. Build the program as it is, with every warning on. Keep its tests green.
2. Pick a small file that calls little else. Rewrite it in C4.
3. Its `pub` functions keep their C names; the compiler writes the header the rest of the program includes.
4. What it still needs from C, declare.
5. Build under `rt(c)`, run the tests, commit. Pick the next file.

```c4
pub extern "c" define legacy_log(msg *u8) i32;     // still in C

pub define checksum(data []u8) u32 {               // now in C4
    var sum u32 := 0;
    for b in data { sum += b as u32; }
    return sum;
}
```

## §17.2 — What to Move First

| Order | Move | Why first |
|---|---|---|
| 1 | code that reads input from outside | where the attacks arrive |
| 2 | string building and parsing | slices end a whole family of bugs |
| 3 | error handling | `tunion` results show which failures were ignored |
| 4 | files, processes, signals | the safe forms are shorter |
| 5 | arithmetic on money, sizes and units | types catch what tests miss |
| 6 | the rest | when you are there anyway |

At the border between the two halves, C's promises are only promises. Check lengths and pointers as they cross into C4, once, and trust them afterwards.

## §17.3 — What Changes Under Your Hands

Most C reads the same. These do not, and a line copied without thought is where they bite.

| In C | In C4 |
|---|---|
| `x = 1` assigns | `x := 1` assigns; `=` compares |
| the familiar precedence table | a repaired one (Volume 1): reread mixed expressions, and add parentheses when in doubt |
| signed and unsigned mix quietly | they do not |
| overflow of signed numbers is undefined | it has a stated policy |
| `#define` and `#ifdef` | constants, inline functions and conditions the compiler checks |
| a pointer and a count | one slice |
| `-1` or `NULL` for failure | a result to match |

For each of the other calls, find the chapter for its job and read **Moving Over**.

<!-- web-nav-bot -->
---

[← Chapter 16 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 18 — The ABI: The Interface Travels With the Binary →](15-abi.html)
<!-- /web-nav-bot -->
