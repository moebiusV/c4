<!-- web-nav-top -->
[← Chapter 11 — libc4: Errors and Buffers](11-errors-buffers.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 13 — Files and Temporary Files →](13-files.html)

---
<!-- /web-nav-top -->

# Chapter 12 — Text In and Out: fmt and scan

*The problem: C cannot reliably tell you whether a string was a number.*

A computer holds a number as bits. People read and type digits. Going from digits to bits is **scanning** (or parsing); going from bits to digits is **formatting**.

## §12.1 — Three Ways to Get It Wrong

```c
int n = atoi("99999999999");     /* undefined behavior */
long v = strtol(s, &end, 10);    /* set errno = 0 first, then
                                    check both errno and end */
```

**Undefined behavior** means the C standard permits anything at all. Bernstein's `scan_ulong` is small and fast, and when the number is too big it **wraps around** in silence, as a counter rolls over. skalibs does better: its scanner stops before the digit that would overflow and reports how many characters it took. The caller must still notice that the count is short.

**From 1979:** V7's `atoi` had the same gap. In a room full of colleagues typing at terminals that was tolerable. Today the digits may come from a stranger who is trying numbers until one breaks you.

## §12.2 — scan Says What Happened

```c4
pub tunion Scanned {
    Value(u64, usize);
    Overflow(usize);
    NoDigits;
}
```
```c4
match (scan_u64(text)) {
    Value(v, used) => take(v, used),
    Overflow(at)   => reject("too large"),
    NoDigits       => reject("not a number"),
}
```

`used` is how many bytes were read. One form hands you the rest of the line; another treats leftovers as an error. You choose by which you call.

## §12.3 — Reading a Port Number

A complete example shows how much C leaves to the caller. The whole job: a string from a configuration file must become a number from 1 to 65535.

```c
#include <errno.h>
#include <stdlib.h>
int parse_port(const char *s, unsigned *out)
{
    char *end;
    if (*s < '0' || *s > '9') return 0;
    errno = 0;
    unsigned long v = strtoul(s, &end, 10);
    if (errno || *end != '\0' || v < 1 || v > 65535)
        return 0;
    *out = (unsigned)v;
    return 1;
}
```

Five separate tests, and each is there because leaving it out is a bug: `strtoul` accepts leading spaces and a minus sign, reports overflow only through `errno`, and stops silently at the first letter.

```c4
type Port is u16 where self in 1..65535;

define parse_port(s []u8) Parsed {
    match (scan_all_u64(s)) {
        Value(v, used) => {
            if (v in 1..65535) { return Parsed.Good(v as Port); }
            return Parsed.OutOfRange;
        },
        Overflow(at) => Parsed.OutOfRange,
        NoDigits     => Parsed.NotANumber,
    }
}
```

The range is stated once, in the type, and the three ways to fail are three names.

## §12.4 — fmt Knows Its Width

How long can a printed number be? In C this is folklore. C4 computes it from the type:

```c4
var text [..20]u8 := "";
fmt(@text, count);        // a u64 needs at most 20 digits
```

A buffer too small for the type does not compile.

## §12.5 — Every Kind of Number

`fmt` and `scan` handle whole numbers of any width in any base from 2 to 36 (your octal included), floating point, decimals, fractions, version numbers and quantities with units.

**Floating point** is the computer's approximate form for numbers with a fractional part. C4 prints the *shortest* text that reads back as the same value, so `0.1` prints as `0.1`, and reading it back gives the *nearest* value the machine can hold. A decimal keeps its places: `12.50` stays `12.50`. There is no locale: a decimal point is a point on every machine.

## §12.6 — Printing a Line

Going the other way, from numbers to text, C's usual tool is printf.

```c
#include <stdio.h>
void report(const char *name, size_t n, double secs)
{
    printf("%s: %d items in %.2f s\n", name, n, secs);
}
```

There is a bug: `%d` expects an `int` and receives a `size_t`. A good compiler warns. A format string read from a file cannot be checked at all, and one supplied by a stranger can be made to overwrite memory.

```c4
define report(out @Writer, name []u8, n usize, secs f64) {
    out.put(name);
    out.put(": ");
    out.put_u64(n);
    out.put(" items in ");
    out.put_fixed(secs, 2);
    out.put(" s\n");
}
```

There is no place for the type and the conversion to disagree.

## §12.7 — No Format Language

`printf` reads a little program, the format string, while your program runs, and trusts that the arguments match. C4 writes typed values one after another. It takes a few more keystrokes, it cannot mismatch, and only the conversions you use are linked.

<!-- web-nav-bot -->
---

[← Chapter 11 — libc4: Errors and Buffers](11-errors-buffers.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 13 — Files and Temporary Files →](13-files.html)
<!-- /web-nav-bot -->
