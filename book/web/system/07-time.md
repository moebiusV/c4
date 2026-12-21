<!-- web-nav-top -->
[← Chapter 8 — Users and Privilege](06-users.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 10 — Signals →](08-signals.html)

---
<!-- /web-nav-top -->

# Chapter 9 — Time and Waiting

## §9.1 — Time That Does Not Run Backwards

Unix counts seconds since 1970. Every few years the astronomers have added a **leap second** to keep clocks in step with the Earth, and the Unix count then repeats itself. **TAI** (International Atomic Time) is a plain count of seconds that never repeats. Bernstein's code used it; skalibs keeps the idea but holds TAI, everyday clock time and lengths of time in look-alike structures, with "now" in a global variable.

**From 1979:** your `time` call returned two 16-bit words, and V7 will not run out until 2038. Plenty of 32-bit systems built since will, on the same day.

C4 gives each its own type. Adding two moments does not compile; subtracting them gives a duration; reading the clock gives you a value to keep.

```c4
let now := clock.read();
let limit := now + seconds(30);
```

## §9.2 — Measuring an Interval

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

## §9.3 — Deadlines, Not Timeouts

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

## §9.4 — Waiting for Many Things

A program often must wait for whichever happens first: a key press, a network message, a timer. `iopause`, from Bernstein, waits on a set of open files until a deadline.

A **signal** is an interruption the kernel delivers to a program, such as the one your interrupt key sends. The function that catches it may run between any two instructions, so it can safely do almost nothing. The **selfpipe** trick has it write one byte into a pipe the program is also waiting on, turning an interruption into ordinary input.

## §9.5 — The Time Family

`time.h` has a count of seconds (`time_t`), a broken-down date (`struct tm`), and routines to turn one into the other and either into text. Unix added finer clocks, and calls for sleeping and waiting that each take time in a different shape.

The trouble is that moments, spans and dates all look like numbers or bare structures, and several routines return a pointer to one shared static answer. C4 gives each its own type and hands you your own copy.

| C | C4 | What the types change |
|---|---|---|
| `time`, `gettimeofday`, `clock_gettime` | `clock.read`, `clock.monotonic` | wall-clock time and elapsed time are different types |
| `difftime` | `t1 - t0` | the result is a duration with a unit |
| `mktime`, `timegm` | `date.to_utc` | a date that does not exist is an error, not silently moved |
| `gmtime`, `localtime`, `asctime`, `ctime` | `t.to_date(zone)` | you get your own copy; the zone is named, never global |
| `strftime`, `strptime` | `fmt` and `scan` on `Date` | no format letters |
| `sleep`, `usleep`, `nanosleep`, `alarm` | `sleep_until` | takes a deadline, so an interruption does not lengthen the wait |
| `select`, `poll` | `iopause` | one call, absolute deadline, any number of descriptors |

## §9.6 — Moving Over

```c
time_t start = time(NULL);
while (!ready() && time(NULL) - start < 30)  /* the clock can jump */
    sleep(1);
```

```c4
let limit := clock.monotonic() + seconds(30);
while (not ready() and clock.monotonic() < limit) {
    sleep_until(clock.monotonic() + seconds(1));
}
```

**Watch for:**

- For each `time_t` decide which it is: a moment, a span, or a date.
- Intervals are measured with the monotonic clock; only what people read uses the wall clock.
- Stored times keep their old format at the file boundary. Convert there.

**Where these come from.**

| Here | The precedent |
|---|---|
| TAI time | djb, and skalibs after him |
| deadlines rather than timeouts, and `iopause` | djb |
| `selfpipe` | djb named the self-pipe trick; skalibs made it a library |
| moments and durations as different types | parallels: Go has `Time` and `Duration`, Rust has `Instant` and `Duration` |

<!-- web-nav-bot -->
---

[← Chapter 8 — Users and Privilege](06-users.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 10 — Signals →](08-signals.html)
<!-- /web-nav-bot -->
