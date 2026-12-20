# {{c:id20800}} — libc4: Errors and Buffers

*The problem: in C, the easiest thing to write is code that ignores failure.*

## {{s:id20801}} — Results, Not errno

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

## {{s:id20802}} — Borrowing From Better Libraries

In the 1990s Daniel J. Bernstein, writing mail and name-server programs that had to survive attack, stopped using most of C's library and wrote small routines of his own. Laurent Bercot's **skalibs** carries them forward. Several of their parts are simply part of C4:

| In djb's code and skalibs | In C4 |
|---|---|
| `stralloc`, a string that knows its length and grows | `[..]u8 in heap` |
| routines that lay numbers out high or low byte first | the types `u16 le`, `u32 be` |
| `alloc` | `in arena(a)`: take from a pool, free the pool at once |
| long families of macros for containers | generics (one definition for any element type) |

High or low byte first matters because machines differ. Your PDP-11 has an order of its own for 32-bit numbers, and C4 can name that too.

## {{s:id20803}} — Buffered Output Without stdio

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

## {{s:id20804}} — Values You Must Finish

A `Writer` is **linear**: it must be used up exactly once, here by `flush` or `discard`. A function that returns early with text still in the buffer does not compile. The same rule guards temporary files ({{c:id21000}}). "Remember to clean up" stops being a habit and becomes a check.

## {{s:id20805}} — Giving Up Politely

A small program often has one right answer to failure: say why and stop.

```c4
die(111, ["serve", "cannot bind", addr_text]);
```

The program's name is passed in, not read from a global.
