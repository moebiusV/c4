<!-- web-nav-top -->
[← Chapter 7 — Time and Waiting](07-time.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 9 — Running Programs and Jobs →](09-programs-jobs.html)

---
<!-- /web-nav-top -->

# Chapter 8 — Signals

*The problem: a signal handler runs in the middle of whatever you were doing, and C lets it do anything.*

## §8.1 — What May Be Done in a Signal Handler

The handler itself is where C programs most often go wrong.

```c
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
static void on_interrupt(int sig)
{
    printf("stopping on %d\n", sig);   /* not allowed */
    exit(1);                           /* not allowed */
}
int main(void)
{
    signal(SIGINT, on_interrupt);
    for (;;) { }
}
```

This works in every test a student will make. The handler may interrupt `printf` itself, halfway through changing its buffer, and then call it again. The result is a hang or garbage, perhaps once in a thousand times.

```c4
var stop atomic u32 release := 0;

pub signal_safe define on_interrupt(sig i32) {
    stop := 1;
}
```

`signal_safe` is a promise the compiler checks: the function, and everything it calls, does only what may be done there. Calling the buffered writer from it is a compile error that names the path of calls.

<!-- web-nav-bot -->
---

[← Chapter 7 — Time and Waiting](07-time.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 9 — Running Programs and Jobs →](09-programs-jobs.html)
<!-- /web-nav-bot -->
