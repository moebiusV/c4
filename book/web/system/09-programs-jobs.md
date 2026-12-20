<!-- web-nav-top -->
[← Chapter 8 — Signals](08-signals.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 10 — Talking Between Processes →](10-ipc.html)

---
<!-- /web-nav-top -->

# Chapter 9 — Running Programs and Jobs

*The problem: starting a program passes on more than you meant to, and its ending comes back as a packed number.*

## §9.1 — Starting a Program in C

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

## §9.2 — Running Programs Without a Shell

C's `system` hands a line to the **shell** (the command interpreter), which splits it at spaces and obeys characters such as `;`. A file name containing those becomes a command. libc4 takes a list of arguments and starts the program directly:

```c4
match (spawn("sort", ([3]str){ "sort", "-u", path })) {
    Child(pid) => wait_for(pid),
    Failed(e)  => report(e),
}
```

A new program inherits open files only if you say so. In Unix since your day it has inherited them unless you said not, and secrets have leaked that way.

## §9.3 — Stopped Is Not Finished

A job you suspend from the keyboard is neither running nor dead. C packs that third case into the same integer.

```c
#include <sys/wait.h>
void report(int status)
{
    if (WIFEXITED(status))        { /* ran to the end */ }
    else if (WIFSIGNALED(status)) { /* killed */ }
    /* forgot WIFSTOPPED: the job sits there, and we think it died */
}
```

```c4
match (wait_for(job)) {
    Exited(code) => finished(code),
    Killed(sig)  => died(sig),
    Stopped(sig) => suspended(job, sig),
}
```

Leave out an arm and it does not compile. The process groups and the terminal hand-over that make job control work are the kernel's, unchanged; C4 only refuses to let you forget a case.

## §9.4 — Small Sharp Tools

Bernstein's and Bercot's programs each prepare one thing (a setting, a limit, a lock) and then turn into the next program in the chain. You will recognise the spirit. The library keeps the calls that make it easy.

<!-- web-nav-bot -->
---

[← Chapter 8 — Signals](08-signals.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 10 — Talking Between Processes →](10-ipc.html)
<!-- /web-nav-bot -->
