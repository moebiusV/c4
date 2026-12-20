<!-- web-nav-top -->
[← Chapter 10 — Files and Temporary Files](10-files.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 12 — Constant Databases, Trees and Random Numbers →](12-cdb-trees-random.html)

---
<!-- /web-nav-top -->

# Chapter 11 — Time, Events, Signals and Processes

*These are the parts of djb's design that C never caught up with.*

## §11.1 — Time That Does Not Run Backwards

`time_t` counts Unix seconds, which repeat or skip at a leap second. djb's libraries count **TAI** (International Atomic Time), which simply counts. skalibs keeps the idea, stores all three of TAI, UTC and durations in similar integer structures, and keeps "now" in one global variable.

C4 gives them distinct types. Adding two points in time does not compile; subtracting them gives a duration; a clock reading is a value you hold.

```c4
let now := clock.read();
let limit := now + seconds(30);
```

## §11.2 — Deadlines, Not Timeouts

A timeout of thirty seconds on each of ten reads allows five minutes. A **deadline** is a moment, shared by all ten:

```c4
match (conn.read_until(buf, limit)) {
    Data(n)   => handle(buf, n),
    End       => done(),
    Late      => give_up(),
    Failed(e) => report(e),
}
```

Every blocking call in libc4 takes one.

## §11.3 — Waiting for Many Things

djb's `iopause` waits for a set of descriptors until a deadline, using `poll` underneath. **selfpipe** turns each signal into a byte on a descriptor, so a signal becomes one more thing to wait for, and the code that runs inside the signal handler shrinks to a single write. libc4 keeps both. Where the system offers `signalfd` or `kqueue`, they are used behind the same interface.

## §11.4 — Running Programs Without a Shell

C's `system` hands a string to a shell, which splits and expands it, and so turns a file name with a space or a semicolon into something else. libc4 takes the arguments as a slice and runs the program directly:

```c4
match (spawn("sort", ["sort", "-u", path])) {
    Child(pid) => wait_for(pid),
    Failed(e)  => report(e),
}
```

Descriptors close on execution by default. Passing one to a child is something you ask for, and passing one to an unrelated process over a Unix socket is a library call.

## §11.5 — Small Sharp Tools

djb's programs are built to be chained: each sets up one thing (an environment, a limit, a lock) and then replaces itself with the next. The library keeps the calls that make this easy, and needs no daemon framework.

<!-- web-nav-bot -->
---

[← Chapter 10 — Files and Temporary Files](10-files.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 12 — Constant Databases, Trees and Random Numbers →](12-cdb-trees-random.html)
<!-- /web-nav-bot -->
