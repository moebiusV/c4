<!-- web-nav-top -->
[← Chapter 11 — Files and Temporary Files](11-files.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 13 — Constant Databases, Trees and Random Numbers →](13-cdb-trees-random.html)

---
<!-- /web-nav-top -->

# Chapter 12 — Time, Events, Signals and Processes

## §12.1 — Time That Does Not Run Backwards

Unix counts seconds since 1970. Every few years the astronomers have added a **leap second** to keep clocks in step with the Earth, and the Unix count then repeats itself. **TAI** (International Atomic Time) is a plain count of seconds that never repeats. Bernstein's code used it; skalibs keeps the idea but holds TAI, everyday clock time and lengths of time in look-alike structures, with "now" in a global variable.

**From 1979:** your `time` call returned two 16-bit words, and V7 will not run out until 2038. Plenty of 32-bit systems built since will, on the same day.

C4 gives each its own type. Adding two moments does not compile; subtracting them gives a duration; reading the clock gives you a value to keep.

```c4
let now := clock.read();
let limit := now + seconds(30);
```

## §12.2 — Deadlines, Not Timeouts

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

## §12.3 — Waiting for Many Things

A program often must wait for whichever happens first: a key press, a network message, a timer. `iopause`, from Bernstein, waits on a set of open files until a deadline.

A **signal** is an interruption the kernel delivers to a program, such as the one your interrupt key sends. The function that catches it may run between any two instructions, so it can safely do almost nothing. The **selfpipe** trick has it write one byte into a pipe the program is also waiting on, turning an interruption into ordinary input.

## §12.4 — Running Programs Without a Shell

C's `system` hands a line to the **shell** (the command interpreter), which splits it at spaces and obeys characters such as `;`. A file name containing those becomes a command. libc4 takes a list of arguments and starts the program directly:

```c4
match (spawn("sort", ["sort", "-u", path])) {
    Child(pid) => wait_for(pid),
    Failed(e)  => report(e),
}
```

A new program inherits open files only if you say so. In Unix since your day it has inherited them unless you said not, and secrets have leaked that way.

## §12.5 — Small Sharp Tools

Bernstein's and Bercot's programs each prepare one thing (a setting, a limit, a lock) and then turn into the next program in the chain. You will recognise the spirit. The library keeps the calls that make it easy.

<!-- web-nav-bot -->
---

[← Chapter 11 — Files and Temporary Files](11-files.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 13 — Constant Databases, Trees and Random Numbers →](13-cdb-trees-random.html)
<!-- /web-nav-bot -->
