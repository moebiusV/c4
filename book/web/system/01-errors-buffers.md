<!-- web-nav-top -->
[← Introduction: The Other Half of the System](00-intro.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 3 — Text In and Out: fmt and scan →](02-fmt-scan.html)

---
<!-- /web-nav-top -->

# Chapter 2 — libc4: Errors and Buffers

*The problem: in C, the easiest thing to write is code that ignores failure.*

## §2.1 — Results, Not errno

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

## §2.2 — Writing All of It

The simplest case, writing some bytes, already has two ways to go wrong. `write` may write fewer bytes than asked, or be interrupted by a signal before writing any. Correct C looks like this, and every program needs it:

```c
#include <errno.h>
#include <unistd.h>
int write_all(int fd, const char *p, size_t n)
{
    while (n > 0) {
        ssize_t w = write(fd, p, n);
        if (w < 0) {
            if (errno == EINTR) continue;
            return -1;
        }
        p += w;
        n -= (size_t)w;
    }
    return 0;
}
```

Most programs call `write` once and hope. In libc4 the loop is written once, in the library, and the single-shot call is the one with the longer name:

```c4
match (write_all(fd, data)) {
    Ok        => done(),
    Failed(e) => report(e),
}
```

## §2.3 — Copying a File

Put reading and writing together and we have a file copy. A first-year exercise, done completely:

```c
#include <unistd.h>
int copy(int in, int out)
{
    char buf[4096];
    ssize_t n;
    while ((n = read(in, buf, sizeof buf)) > 0)
        if (write(out, buf, (size_t)n) != n)
            return -1;
    return (int)n;
}
```

This treats a short write as an error and an interrupted read as an error, and reports neither which side failed nor why.

```c4
define copy(src Fd, dst Fd) Copied {
    var buf [4096]u8 := 0;
    loop {
        match (read(src, @buf)) {
            End       => { return Copied.Done; },
            Failed(e) => { return Copied.ReadFailed(e); },
            Data(n)   => {
                match (write_all(dst, buf[0...n])) {
                    Ok        => {},
                    Failed(e) => { return Copied.WriteFailed(e); },
                }
            },
        }
    }
}
```

It is longer. Every line of the extra length is something that happens to real files, and the caller now learns which.

## §2.4 — Borrowing From Better Libraries

In the 1990s Daniel J. Bernstein, writing mail and name-server programs that had to survive attack, stopped using most of C's library and wrote small routines of his own. Laurent Bercot's **skalibs** carries them forward. Several of their parts are simply part of C4:

| In djb's code and skalibs | In C4 |
|---|---|
| `stralloc`, a string that knows its length and grows | `[..]u8 in heap` |
| routines that lay numbers out high or low byte first | the types `u16 le`, `u32 be` |
| `alloc` | `in arena(a)`: take from a pool, free the pool at once |
| long families of macros for containers | generics (one definition for any element type) |

High or low byte first matters because machines differ. Your PDP-11 has an order of its own for 32-bit numbers, and C4 can name that too.

## §2.5 — Buffered Output Without stdio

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

## §2.6 — Values You Must Finish

A `Writer` is **linear**: it must be used up exactly once, here by `flush` or `discard`. A function that returns early with text still in the buffer does not compile. The same rule guards temporary files (Chapter 6). "Remember to clean up" stops being a habit and becomes a check.

## §2.7 — Giving Up Politely

A small program often has one right answer to failure: say why and stop.

```c4
die(111, ([3]str){ "serve", "cannot bind", addr });
```

The program's name is passed in, not read from a global.

## §2.8 — The stdio Family

`stdio.h` is the family most C programs meet first: open a stream, read or write it, close it. A `FILE *` is a descriptor with a buffer in front of it, which saves a great many trips to the kernel.

Its members share three habits. They report trouble quietly, through a special value and a flag you must remember to ask about. They keep the buffer out of sight, so output can sit unwritten when a program dies, or be written twice after a `fork`. And they trust you about lengths.

C4 keeps the idea, a buffer in front of a descriptor, and takes the habits out. The buffer is yours and you can see it. Every call says what happened. A writer must be finished before it goes away.

| C | C4 | What the types change |
|---|---|---|
| `fopen`, `fdopen`, `freopen` | `open`, `writer`, `reader` | failure is a case to match, and mode is not a string to mistype |
| `fclose`, `fflush` | `close`, `flush` | the writer is linear: forgetting does not compile |
| `fread`, `fgetc`, `getc`, `getchar` | `read`, `reader.byte` | end, failure and data are three different cases; no `EOF` hiding in an `int` |
| `fwrite`, `fputc`, `fputs`, `puts`, `putchar` | `put` | takes a slice, so the length travels with the bytes |
| `fgets`, `getline`, `gets` | `reader.line` | a line too long for your buffer says so; `gets` has no successor |
| `ungetc` | `reader.peek` | look without taking |
| `fseek`, `ftell`, `rewind`, `fgetpos`, `fsetpos` | `seek`, `position` | positions are 64-bit and of their own type |
| `setvbuf`, `setbuf` | the buffer you pass to `writer` | its size is in its type |
| `ferror`, `feof`, `clearerr`, `perror`, `strerror` | the result of each call | no flag to remember to ask about, no `errno` |
| `stdin`, `stdout`, `stderr` | `stdin_fd` and friends | descriptors, not hidden streams |

## §2.9 — Moving Over

```c
FILE *f = fopen(path, "r");
if (!f) return -1;
while (fgets(line, sizeof line, f))
    handle(line);
fclose(f);                 /* a read error looks like the end */
```

```c4
match (open_at(dir, name, Read)) {
    Failed(e) => report(e),
    Ok(f)     => {
        var src Reader := reader(f, @space);
        loop {
            match (src.line()) {
                Data(text) => handle(text),
                End        => { break; },
                TooLong    => { src.close(); return report_long(); },
                Failed(e)  => { src.close(); return report(e); },
            }
        }
        src.close();
    },
}
```

**Watch for:**

- The line comes without its newline, and a long line is no longer split silently into two.
- Nothing is flushed for you at exit. Every writer is finished by name.
- While C's `stdout` and a libc4 writer share a descriptor, flush one before using the other.

**Where these come from.**

| Here | The precedent |
|---|---|
| `tunion` results and a `match` that lists every case | the algebraic types of ML and Rust |
| the retry loop written once, in the library | djb's and skalibs' `allwrite` |
| a writer over a buffer you supply | djb's `buffer` |
| `die` with status 111 | djb's `strerr_die` routines, and his custom that 111 means a failure that may pass and 100 one that will not |

<!-- web-nav-bot -->
---

[← Introduction: The Other Half of the System](00-intro.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 3 — Text In and Out: fmt and scan →](02-fmt-scan.html)
<!-- /web-nav-bot -->
