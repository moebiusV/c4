<!-- web-nav-top -->
[← Chapter 4 — Strings, Memory and Characters](02a-strings-memory.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 6 — Files and Temporary Files →](04-files.html)

---
<!-- /web-nav-top -->

# Chapter 5 — Descriptors

*The problem: a file descriptor is a small integer, and C will do arithmetic with it.*

## §5.1 — The Number That Gets Reused

```c
#include <unistd.h>
void done(int log, int data)
{
    close(log);
    /* ... another part of the program opens a file, and gets the same number ... */
    close(log);          /* closes that file instead */
    write(data, "x", 1);
}
```

The kernel hands out the lowest free number, so a stale one soon means something else. Forgetting to close is the other half: a server leaks one descriptor per request until it can open nothing at all.

In C4 a descriptor is a type of its own, `Fd`, and it is **linear**: the compiler checks that each one is used up exactly once, by closing it or by handing it to something that will.

```c4
define done(log Fd, data Fd) {
    log.close();
    log.close();        // does not compile: log is gone
}                       // does not compile: data was never closed
```

A new `Fd` is not passed to programs you start unless you say so.

## §5.2 — Short Is Normal

`read` and `write` may move fewer bytes than you asked, on a pipe, a socket or an interrupted call. C programs that assume otherwise work until the day the data is large.

```c
#include <errno.h>
#include <unistd.h>
int write_all(int fd, const char *p, size_t n)
{
    while (n > 0) {
        ssize_t w = write(fd, p, n);
        if (w < 0) { if (errno == EINTR) continue; return -1; }
        p += w;
        n -= (size_t)w;
    }
    return 0;
}
```

Everyone writes this loop, and some write it wrong. libc4 has it once, as `write_all` and `read_full`; the single transfer is still there under its own name when you want it.

## §5.3 — The Descriptor Family

Below `stdio` are the Unix calls themselves. A **descriptor** is a small number standing for an open file, pipe, terminal or connection, and one set of calls serves them all. It is the best idea in the system and C4 does not touch it.

What is weak is the number. It is an `int`, so the compiler will add to it, store it where a length belongs, close it twice, or use it after closing, when it may already name another file.

| C | C4 | What the types change |
|---|---|---|
| `open`, `openat`, `creat` | `open_at` | returns an `Fd`, a type of its own; close-on-exec unless you ask otherwise |
| `close` | `close` | an `Fd` is closed or passed on exactly once, so it cannot be used afterwards |
| `read`, `write` | `read`, `write_all` | short transfers are finished for you; the single shot is the long name |
| `pread`, `pwrite`, `lseek` | `read_at`, `write_at`, `seek` | offsets are 64-bit and not to be confused with lengths |
| `dup`, `dup2`, `dup3` | `dup`, or the list given to `spawn` | who holds which descriptor is written down |
| `fcntl` | one function per request | no untyped third argument |

## §5.4 — Moving Over

```c
while ((n = read(fd, buf, sizeof buf)) < 0 && errno == EINTR)
    ;
if (n < 0) { perror("read"); close(fd); return -1; }
```

```c4
match (read(fd, @buf)) {
    Data(n)   => handle(buf[0...n]),
    End       => done(),
    Failed(e) => report(e),
}
```

**Watch for:**

- Delete your retry loops. The library resumes after an interruption.
- Code that stored `-1` to mean "no descriptor" becomes an optional `Fd`.
- A descriptor closed on one path and not another now fails to compile. Those are real leaks.

**Where these come from.**

| Here | The precedent |
|---|---|
| `open_at`, relative to a directory | POSIX `openat` |
| close-on-exec unless you ask otherwise | the flag skalibs offers on request, made the default |
| a descriptor that is its own type and is closed once | a parallel: Rust's `OwnedFd` |

<!-- web-nav-bot -->
---

[← Chapter 4 — Strings, Memory and Characters](02a-strings-memory.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 6 — Files and Temporary Files →](04-files.html)
<!-- /web-nav-bot -->
