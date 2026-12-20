<!-- web-nav-top -->
[← Chapter 17 — Converting Between Numbers](17-conversions.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Afterword: Open Questions →](19-open.html)

---
<!-- /web-nav-top -->

# Chapter 18 — Lineage: djb, skalibs, and What Changed

*Nothing here was invented from nothing.*

## §18.1 — Bernstein's Routines

Between the middle 1990s and about 2001, Daniel J. Bernstein wrote qmail (mail), djbdns (the Internet's name lookups), daemontools (keeping services running) and cdb. They became known for having very few security holes. Underneath them lay small routines that avoided most of C's library: `stralloc`, `buffer`, `fmt` and `scan`, TAI time, `iopause`. They were never issued as one library; each program carried its own copy.

## §18.2 — skalibs

Laurent Bercot's skalibs is a maintained library that rebuilds those routines on modern standard types and adds much: deadlines, `selfpipe`, safe file replacement, trees and pools, passing open files between programs, starting programs, hashes and random numbers, today's Internet addresses, and probing of the system at build time. It is free to use under the ISC licence, and documented in web pages.

## §18.3 — The Same Small Job Three Ways

One small job shows the difference between the three. Appending a number to a growing string shows the lineage plainly. With the C library:

```c
#include <stdio.h>
#include <stdlib.h>
int add_num(char **s, size_t *len, unsigned long v)
{
    int need = snprintf(NULL, 0, "%lu", v);
    char *p = realloc(*s, *len + (size_t)need + 1);
    if (!p) return 0;
    snprintf(p + *len, (size_t)need + 1, "%lu", v);
    *s = p;
    *len += (size_t)need;
    return 1;
}
```

With djb's routines, the string knows its own length and room, and the conversion is a plain function:

```c
/* needs djb's stralloc.h and fmt.h */
int add_num(stralloc *s, unsigned long v)
{
    char buf[FMT_ULONG];
    return stralloc_catb(s, buf, fmt_ulong(buf, v));
}
```

In C4 the growable string is a type of the language and the buffer size is the compiler's business:

```c4
define add_num(s @[..]u8 in heap, v u64) Appended {
    return s.append_u64(v);
}
```

Read the three in order. Each step removes something the programmer had to get right by hand. The result of `stralloc_catb` may still be ignored; the C4 result may not.

## §18.4 — What C4 Changes

| In the originals | In libc4 |
|---|---|
| Failures you may ignore | results you must handle |
| Buffers and temporary files you must remember | values the compiler makes you finish |
| Clock reading and program name in globals | ordinary values |
| Macros for containers | generics |
| Buffer sizes picked by hand | computed from the type |
| Number scanners that wrap or stop short | a stated overflow result |
| 4-gigabyte limit in cdb | 64-bit, old files still read |
| Look-alike types for kinds of time | distinct types |
| Open files inherited unless you object | inherited only if you ask |
| Predictable hashing | secret-keyed where strangers supply keys |
| No manual pages or random-input testing in the source | both from the first release |

**Fuzzing**, or random-input testing, feeds a program millions of malformed inputs and watches for crashes.

## §18.5 — What the Originals Could Take

Several improvements need no new language. skalibs could sync the directory after a rename, use unnamed files where Linux offers them, gain a 64-bit cdb, key its hashes, report overflow as its own outcome, and ship manual pages and fuzz tests.

Whether libc4 should be written afresh in C4 from these designs, which is the proposal, or call skalibs, is still to be decided.

<!-- web-nav-bot -->
---

[← Chapter 17 — Converting Between Numbers](17-conversions.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Afterword: Open Questions →](19-open.html)
<!-- /web-nav-bot -->
