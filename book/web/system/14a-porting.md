<!-- web-nav-top -->
[← Chapter 17 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 1 — How Source Code Becomes a Running Program →](14b-linking.html)

---
<!-- /web-nav-top -->

# Chapter 18 — Porting a C Program

*The rule: the program keeps working while it moves.*

## §18.1 — The Translator

You do not retype a C program. `c4 translate` reads C of every age, from the dialect of 1979 to today's, and writes it as C4. Your comments stay where you put them, and so does your indentation.

```c
/* sum the bytes; good enough for now */
sum(p, n)
char *p;
{
    int s;

    s = 0;
    while (n--)
        s =+ *p++;      /* p may be odd */
    return(s);
}
```

```c4
/* sum the bytes; good enough for now */
pub define sum(p *i8, n i16) i16 {
    var s i16 := 0;

    while (n-- <> 0) {
        s += !p++;      /* p may be odd */
    }
    return (s);
}
```

The result means what the original meant on the machine it was written for. Here that was a PDP-11, so `int` is 16 bits and `char` is signed. The old `=+` is written the modern way, and the pointer is followed with `!`.

It translates what you wrote and does not guess what you meant. A pointer and a count stay a pointer and a count until you make them a slice. That second step is yours, and the rest of this chapter is about taking it.

Each dialect of C has a HyperBNF grammar, and a version of that grammar with **rewrite rules** (for each piece of C it recognises, what C4 to write) is the translator. The compiler comes from the same tool: the C4 grammar, wired to LLVM (the toolkit that turns it into machine code). The translator's first job was Unix, Seventh Edition.

## §18.2 — One File at a Time

Do not rewrite a working program. Move it. C4 and C call each other and link together, so the program can run, and pass its tests, after every step.

1. Build the program as it is, with every warning on. Keep its tests green.
2. Pick a small file that calls little else. Translate it.
3. Build under `rt(c)`, run the tests, commit.
4. Now tighten that file: slices, results, types. Run the tests again and commit again.
5. Pick the next file.

Translated files keep their C names, so the rest of the program does not notice. The compiler writes the header it includes. What a C4 file still needs from C, it declares:

```c4
pub extern "c" define legacy_log(msg *u8) i32;     // still in C
```

You can also translate the whole tree at once and tighten at leisure. Either way there is no day on which the program does not work.

## §18.3 — What to Tighten First

| Order | Tighten | Why first |
|---|---|---|
| 1 | code that reads input from outside | where the attacks arrive |
| 2 | string building and parsing | slices end a whole family of bugs |
| 3 | error handling | `tunion` results show which failures were ignored |
| 4 | files, processes, signals | the safe forms are shorter |
| 5 | arithmetic on money, sizes and units | types catch what tests miss |
| 6 | the rest | when you are there anyway |

At the border between the two halves, C's promises are only promises. Check lengths and pointers as they cross into C4, once, and trust them afterwards.

## §18.4 — Reading What Came Out

Most of it reads like the C you know. The translator handles these differences; know them before you edit.

| In C | In C4 |
|---|---|
| `x = 1` assigns | `x := 1` assigns; `=` compares |
| the familiar precedence table | a repaired one (Volume 1): reread mixed expressions, and add parentheses when in doubt |
| signed and unsigned mix quietly | they do not |
| overflow of signed numbers is undefined | it has a stated policy |
| `#define` and `#ifdef` | constants, inline functions and conditions the compiler checks |
| a pointer and a count | one slice |
| `extern T x[]` or flexible `char d[]` | `[*]T` (quarantined C-ABI unbounded array, until tightened to a slice or sibling-bound field) |
| `-1` or `NULL` for failure | a result to match |

When you replace a C library call with a libc4 one, find the chapter for its job and read **Moving Over**.

**Where these come from.** The translator is a use of HyperBNF's rewrite rules. Moving a large C program by machine and keeping its comments has been done before: Go's own compiler went from C to Go that way. Zig's `translate-c` also translates C by machine.

<!-- web-nav-bot -->
---

[← Chapter 17 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 1 — How Source Code Becomes a Running Program →](14b-linking.html)
<!-- /web-nav-bot -->
