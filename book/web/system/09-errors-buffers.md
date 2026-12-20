<!-- web-nav-top -->
[← Chapter 8 — Runtime Profiles: From Nothing to Living With C](08-profiles.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 10 — Text In and Out: fmt and scan →](10-fmt-scan.html)

---
<!-- /web-nav-top -->

# Chapter 9 — libc4: Errors and Buffers

*The problem: in C, the easiest thing to write is code that ignores failure.*

## §9.1 — Results, Not errno

```c
/* Standard C: V7 style, still current */
n = read(fd, buf, sizeof buf);
/* n < 0? look in errno.  n == 0? end.  n short? go on. */
```
```c4
// C4: every outcome is named, and every one must be handled
match (read(fd, buf)) {
    Data(n)   => handle(buf, n),
    End       => done(),
    Failed(e) => report(e),
}
```

A `tunion` (a value that is exactly one of several named cases, and knows which) replaces the return code. `match` must list every case, so forgetting the failure will not compile. There is no `errno`. It was one variable for the whole program, which was fine with one thing happening at a time.

## §9.2 — Borrowing From Better Libraries

In the 1990s Daniel J. Bernstein, writing mail and name-server programs that had to survive attack, stopped using most of C's library and wrote small routines of his own. Laurent Bercot's **skalibs** carries them forward. Several of their parts are simply part of C4:

| In djb's code and skalibs | In C4 |
|---|---|
| `stralloc`, a string that knows its length and grows | `[..]u8 in heap` |
| routines that lay numbers out high or low byte first | the types `u16 le`, `u32 be` |
| `alloc` | `in arena(a)`: take from a pool, free the pool at once |
| long families of macros for containers | generics (one definition for any element type) |

High or low byte first matters because machines differ. Your PDP-11 has an order of its own for 32-bit numbers, and C4 can name that too.

## §9.3 — Buffered Output Without stdio

Asking the kernel to write one character at a time is slow, so programs collect output in a **buffer** and write it in one go.

```c4
var out Writer := writer(stdout_fd, @space);
out.put("served ");
out.put_u64(count);
out.put("\n");
match (out.flush()) {
    Ok        => done(),
    Failed(e) => report(e),
}
```

You supply the buffer (`space`), so nothing is allocated and you can see its size. There is no format string. `put_u64` brings in the code that prints a whole number and nothing else.

## §9.4 — Values You Must Finish

A `Writer` is **linear**: it must be used up exactly once, here by `flush` or `discard`. A function that returns early with text still in the buffer does not compile. The same rule guards temporary files (Chapter 11). "Remember to clean up" stops being a habit and becomes a check.

## §9.5 — Giving Up Politely

A small program often has one right answer to failure: say why and stop.

```c4
die(111, ["serve", "cannot bind", addr_text]);
```

The program's name is passed in, not read from a global.

<!-- web-nav-bot -->
---

[← Chapter 8 — Runtime Profiles: From Nothing to Living With C](08-profiles.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 10 — Text In and Out: fmt and scan →](10-fmt-scan.html)
<!-- /web-nav-bot -->
