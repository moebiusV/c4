<!-- web-nav-top -->
[← Chapter 9 — Time and Waiting](07-time.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 11 — Running Programs and Jobs →](09-programs-jobs.html)

---
<!-- /web-nav-top -->

# Chapter 10 — Signals

*The problem: a signal handler runs in the middle of whatever you were doing, and C lets it do anything.*

## §10.1 — What May Be Done in a Signal Handler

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

## §10.2 — The Signal Family

A signal interrupts a program between any two instructions and runs a function you named. The family installs that function, sends signals, and holds them off for a while.

The difficulty is what the function may safely do, which is very little, and C gives no help in knowing it. The C4 versions make the compiler the one who knows.

| C | C4 | What the types change |
|---|---|---|
| `signal`, `sigaction` | `on_signal` | the handler must be `signal_safe`, or it does not compile |
| `raise`, `kill` | `raise`, `kill` | a signal is an enumerated type, a process is not a bare number |
| `sigprocmask`, `sigsuspend` | `selfpipe` | a signal arrives as bytes you wait for like any other |
| `abort` | `trap` | says what failed and where |

## §10.3 — Moving Over

```c
volatile sig_atomic_t stop;
void on_int(int sig) { stop = 1; printf("bye\n"); }  /* unsafe */
```

```c4
var stop atomic u32 release := 0;

pub signal_safe define on_interrupt(sig i32) {
    stop := 1;
}
```

**Watch for:**

- Handlers that print, allocate or lock will not compile. Move that work to the code that watches the flag.
- A program that waits for both data and signals should read the signals from a `selfpipe`.

**Where these come from.**

| Here | The precedent |
|---|---|
| what a handler may do | POSIX's list of async-signal-safe functions, with the compiler now checking it |
| an `atomic` flag with its memory order in the type | the memory model of C11 and C++11 |
| signals read as input | djb's self-pipe trick; Linux's `signalfd` is a parallel |

<!-- web-nav-bot -->
---

[← Chapter 9 — Time and Waiting](07-time.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 11 — Running Programs and Jobs →](09-programs-jobs.html)
<!-- /web-nav-bot -->
