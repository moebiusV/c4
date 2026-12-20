<!-- web-nav-top -->
[← Chapter 13 — Files and Temporary Files](13-files.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 15 — Constant Databases, Trees and Random Numbers →](15-cdb-trees-random.html)

---
<!-- /web-nav-top -->

# Chapter 14 — Time, Events, Signals and Processes

## §14.1 — Time That Does Not Run Backwards

Unix counts seconds since 1970. Every few years the astronomers have added a **leap second** to keep clocks in step with the Earth, and the Unix count then repeats itself. **TAI** (International Atomic Time) is a plain count of seconds that never repeats. Bernstein's code used it; skalibs keeps the idea but holds TAI, everyday clock time and lengths of time in look-alike structures, with "now" in a global variable.

**From 1979:** your `time` call returned two 16-bit words, and V7 will not run out until 2038. Plenty of 32-bit systems built since will, on the same day.

C4 gives each its own type. Adding two moments does not compile; subtracting them gives a duration; reading the clock gives you a value to keep.

```c4
let now := clock.read();
let limit := now + seconds(30);
```

## §14.2 — Measuring an Interval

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

## §14.3 — Deadlines, Not Timeouts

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

## §14.4 — Waiting for Many Things

A program often must wait for whichever happens first: a key press, a network message, a timer. `iopause`, from Bernstein, waits on a set of open files until a deadline.

A **signal** is an interruption the kernel delivers to a program, such as the one your interrupt key sends. The function that catches it may run between any two instructions, so it can safely do almost nothing. The **selfpipe** trick has it write one byte into a pipe the program is also waiting on, turning an interruption into ordinary input.

## §14.5 — What May Be Done in a Signal Handler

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

## §14.6 — Starting a Program in C

Running another program is the classic pair of Unix calls.

```c
#include <sys/wait.h>
#include <unistd.h>
int run_sort(char *path)
{
    pid_t pid = fork();
    if (pid < 0) return -1;
    if (pid == 0) {
        execlp("sort", "sort", "-u", path, (char *)0);
        _exit(127);
    }
    int status;
    if (waitpid(pid, &status, 0) < 0) return -1;
    return status;
}
```

`fork` makes a copy of the running program and `execlp` replaces the copy with another. It is an elegant pair, and you from 1979 know it well. It goes wrong when the program has several threads, since only one is copied and any lock the others held stays locked for ever; and the returned `status` is a packed number that must be taken apart with macros. libc4's `spawn` does the pair in one step and returns a `tunion`: exited with a code, or killed by a signal.

## §14.7 — Running Programs Without a Shell

C's `system` hands a line to the **shell** (the command interpreter), which splits it at spaces and obeys characters such as `;`. A file name containing those becomes a command. libc4 takes a list of arguments and starts the program directly:

```c4
match (spawn("sort", ([3]str){ "sort", "-u", path })) {
    Child(pid) => wait_for(pid),
    Failed(e)  => report(e),
}
```

A new program inherits open files only if you say so. In Unix since your day it has inherited them unless you said not, and secrets have leaked that way.

## §14.8 — Small Sharp Tools

Bernstein's and Bercot's programs each prepare one thing (a setting, a limit, a lock) and then turn into the next program in the chain. You will recognise the spirit. The library keeps the calls that make it easy.

<!-- web-nav-bot -->
---

[← Chapter 13 — Files and Temporary Files](13-files.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 15 — Constant Databases, Trees and Random Numbers →](15-cdb-trees-random.html)
<!-- /web-nav-bot -->
