<!-- web-nav-top -->
[← Chapter 11 — Running Programs and Jobs](09-programs-jobs.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 13 — The Network →](11-network.html)

---
<!-- /web-nav-top -->

# Chapter 12 — Talking Between Processes

*The problem: two programs talking, and one of them leaves.*

## §12.1 — Writing to Nobody

Write to a pipe whose reader has gone and the kernel sends a signal, `SIGPIPE`, whose default is to kill the writer. That suits `yes | head`. It does not suit a server, which vanishes without a message.

```c4
match (out.write_all(reply)) {
    Ok                 => next(),
    Failed(BrokenPipe) => drop_client(),
    Failed(e)          => report(e),
}
```

For sockets the library asks the kernel not to send the signal. For pipes the signal is a setting of the whole program, which may be sharing it with C code, so the program says it once; the library never changes it on its own.

## §12.2 — The Path That Was Cut

A local socket is named by a path, and the structure holding it has room for about a hundred bytes.

```c
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
void name_it(struct sockaddr_un *a, const char *path)
{
    memset(a, 0, sizeof *a);
    a->sun_family = AF_UNIX;
    strncpy(a->sun_path, path, sizeof a->sun_path - 1);   /* silently shorter */
}
```

Two different long paths become the same socket. In C4 a path that does not fit is an error.

## §12.3 — Handing Over an Open File

One process can send another an open descriptor over a local socket: the receiver gets the file without ever being allowed to open it. C does this with a block of **control messages** built by macros, famous for being copied from one program to the next. skalibs wraps it in two calls, and so does libc4. The `Fd` is linear, so sending it gives it up, or says plainly that you are keeping a copy.

```c4
match (peer.send_fd(log)) {       // log is gone from here
    Ok        => done(),
    Failed(e) => report(e),
}
```

**Where these come from.**

| Here | The precedent |
|---|---|
| sockets that send no `SIGPIPE` | `MSG_NOSIGNAL`, now in POSIX |
| passing a descriptor in one call | skalibs |

<!-- web-nav-bot -->
---

[← Chapter 11 — Running Programs and Jobs](09-programs-jobs.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 13 — The Network →](11-network.html)
<!-- /web-nav-bot -->
