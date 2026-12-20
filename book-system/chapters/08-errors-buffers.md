# {{c:id00800}} — libc4: Errors and Buffers

*The problem: in C, doing nothing about a failure is the easiest thing to write.*

## {{s:id08001}} — Results, Not errno

```c
/* Standard C */
ssize_t n = read(fd, buf, sizeof buf);
/* n < 0? then errno. n == 0? end. n short? keep going. */
```
```c4
// C4: the outcomes are variants, and all must be handled
match (read(fd, buf)) {
    Data(n)   => handle(buf, n),
    End       => done(),
    Failed(e) => report(e),
}
```

A `tunion` (a value that is exactly one of several named cases) replaces the return code and the global. `match` requires every case, so forgetting the failure is a compile error. There is no `errno`, so there is nothing for another thread or a signal handler to overwrite.

## {{s:id08002}} — What the Language Already Gives

D. J. Bernstein's small libraries, written for qmail and djbdns, and Laurent Bercot's **skalibs**, which carries them forward, were written to get around C. Several of their parts are simply language features in C4:

| In djb and skalibs | In C4 |
|---|---|
| `stralloc`, a counted growable string | `[..]u8 in heap` |
| byte-order pack and unpack routines | `u16 le`, `u32 be` |
| `alloc` | `in arena(a)` |
| `genalloc` and other macro layers | generics |

The parts worth keeping are the designs, and the next chapters keep them.

## {{s:id08003}} — Buffered I/O Without stdio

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

The caller supplies the buffer, so buffering allocates nothing and its size is in plain sight. There is no format string: each write has a type, and `put_u64` links the integer formatter and nothing else. Printing an integer never drags in the floating-point printer.

## {{s:id08004}} — Linear Values

A `Writer` is **linear**: it must be used up exactly once, here by `flush` or by `discard`. A function that returns early with a full buffer does not compile. The same rule guards temporary files ({{c:id01000}}), and it is how C4 turns "remember to clean up" from a habit into a check.

## {{s:id08005}} — Fatal Errors

Small programs often have one right answer to failure: say why and stop. skalibs has a family of macros for this, numbered by argument count. In C4 it is one generic call taking a slice of strings:

```c4
die(111, ["serve", "cannot bind", addr_text]);
```

The program's name is passed, not read from a global.
