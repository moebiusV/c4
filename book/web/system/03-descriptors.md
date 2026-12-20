<!-- web-nav-top -->
[← Chapter 2 — Text In and Out: fmt and scan](02-fmt-scan.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 4 — Files and Temporary Files →](04-files.html)

---
<!-- /web-nav-top -->

# Chapter 3 — Descriptors

*The problem: a file descriptor is a small integer, and C will do arithmetic with it.*

## §3.1 — The Number That Gets Reused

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

## §3.2 — Short Is Normal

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

<!-- web-nav-bot -->
---

[← Chapter 2 — Text In and Out: fmt and scan](02-fmt-scan.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 4 — Files and Temporary Files →](04-files.html)
<!-- /web-nav-bot -->
