<!-- web-nav-top -->
[← Chapter 6 — Users and Privilege](06-users.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 8 — Signals →](08-signals.html)

---
<!-- /web-nav-top -->

# Chapter 7 — Time and Waiting

## §7.1 — Time That Does Not Run Backwards

Unix counts seconds since 1970. Every few years the astronomers have added a **leap second** to keep clocks in step with the Earth, and the Unix count then repeats itself. **TAI** (International Atomic Time) is a plain count of seconds that never repeats. Bernstein's code used it; skalibs keeps the idea but holds TAI, everyday clock time and lengths of time in look-alike structures, with "now" in a global variable.

**From 1979:** your `time` call returned two 16-bit words, and V7 will not run out until 2038. Plenty of 32-bit systems built since will, on the same day.

C4 gives each its own type. Adding two moments does not compile; subtracting them gives a duration; reading the clock gives you a value to keep.

```c4
let now := clock.read();
let limit := now + seconds(30);
```

## §7.2 — Measuring an Interval

The simplest use of a clock is to measure how long something takes.

```c
#include <time.h>
long elapsed(void (*work)(void))
{
    time_t start = time(NULL);
    work();
    return (long)(time(NULL) - start);   /* may be negative */
}
```

`time` gives the time of day, which an administrator, or the program that synchronizes clocks over the network, may set back while `work` is running. C programmers who know this use `clock_gettime` with `CLOCK_MONOTONIC`; nothing stops them using the wrong one, because both give the same type.

```c4
define elapsed(work define()) Duration {
    let start := clock.monotonic();
    work();
    return clock.monotonic() - start;
}
```

A reading of the monotonic clock and a time of day are different types. Subtracting one from the other does not compile.

## §7.3 — Deadlines, Not Timeouts

A 30-second timeout on each of ten reads lets the whole job take five minutes. A **deadline** is a moment shared by all ten:

```c4
match (conn.read_until(buf, limit)) {
    Data(n)   => handle(buf, n),
    End       => done(),
    Late      => give_up(),
    Failed(e) => report(e),
}
```

Every call in libc4 that can wait takes one.

## §7.4 — Waiting for Many Things

A program often must wait for whichever happens first: a key press, a network message, a timer. `iopause`, from Bernstein, waits on a set of open files until a deadline.

A **signal** is an interruption the kernel delivers to a program, such as the one your interrupt key sends. The function that catches it may run between any two instructions, so it can safely do almost nothing. The **selfpipe** trick has it write one byte into a pipe the program is also waiting on, turning an interruption into ordinary input.

<!-- web-nav-bot -->
---

[← Chapter 6 — Users and Privilege](06-users.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 8 — Signals →](08-signals.html)
<!-- /web-nav-bot -->
