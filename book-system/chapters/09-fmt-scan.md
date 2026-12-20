# {{c:id00900}} — Text In and Out: fmt and scan

*The problem: C cannot reliably tell you whether a string was a number.*

## {{s:id09001}} — Three Ways to Get It Wrong

```c
int n = atoi("99999999999");            /* undefined behavior */
long v = strtol(s, &end, 10);           /* set errno = 0 first, */
                                        /* then check errno and end */
```

djb's `scan_ulong` is smaller and faster, and on overflow it wraps around in silence. skalibs does better: its scanners stop before the digit that would overflow and report how many characters they took. The caller must still notice that the count is short, and a count of zero is the only sign of error.

## {{s:id09002}} — scan Returns What Happened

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

`used` says how many bytes were consumed. A prefix scan hands you the rest of the line; a whole-string scan treats leftover bytes as an error. You choose by which you call.

## {{s:id09003}} — fmt Knows Its Own Width

In C the size of a buffer for a number is folklore, and in skalibs it is a named constant you must pick correctly. C4 computes it from the type:

```c4
var text [..20]u8;
fmt(@text, count);        // count is u64: at most 20 digits
```

A buffer too small for the type is a compile error.

## {{s:id09004}} — Every Number Type

`fmt` and `scan` cover integers of any width in any base from 2 to 36, floating point, `decimal`, rationals, `version` values and values with units.

- Floating-point output is the **shortest** text that reads back as the same value, so `0.1` prints as `0.1`, and a round trip loses nothing.
- Floating-point input is **correctly rounded**: the nearest representable value, always.
- Decimals keep their scale: `12.50` stays `12.50`.
- There is **no locale**. A decimal point is a point on every machine. Presentation for readers in a particular country is a separate library's work.

## {{s:id09005}} — No Format Language

`printf` interprets a little program at run time, and its arguments are unchecked unless the compiler chooses to look. C4 writes typed values one after another. It is slightly longer to type, and each conversion used is exactly what gets linked.
