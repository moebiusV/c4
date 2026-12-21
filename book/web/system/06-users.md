<!-- web-nav-top -->
[← Chapter 7 — Terminals and Devices](05-terminals.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 9 — Time and Waiting →](07-time.html)

---
<!-- /web-nav-top -->

# Chapter 8 — Users and Privilege

*The problem: a program that thinks it gave up its powers, and did not.*

## §8.1 — The Answer That Changes Under You

```c
#include <pwd.h>
#include <stdio.h>
void show(const char *a, const char *b)
{
    struct passwd *x = getpwnam(a);
    struct passwd *y = getpwnam(b);      /* overwrites x */
    if (x && y) printf("%s %s\n", x->pw_name, y->pw_name);   /* b b */
}
```

`getpwnam` returns a pointer into storage inside the library, the same storage each time. libc4 returns a value that is yours, placed in an arena you name.

```c4
match (user.lookup(name, in arena(a))) {
    Found(u)  => greet(u),
    Missing   => refuse(name),
    Failed(e) => report(e),
}
```

`Missing` and `Failed` are different answers. In C both are a null pointer unless you remembered to clear `errno` first.

## §8.2 — Stepping Down

A server starts with the administrator's powers to open a protected port, then gives them up.

```c
#include <unistd.h>
void step_down(uid_t uid)
{
    setuid(uid);        /* unchecked; and the groups are still root's */
}
```

Three calls are needed, in one order: the extra groups, the group, the user. After the user is changed it is too late for the other two. If any fails and nobody looks, the program carries on with full powers.

```c4
match (user.drop_to(account)) {
    Ok        => serve(),
    Failed(e) => die(e),
}
```

One call, the right order, and the compiler will not let the result go unread.

## §8.3 — Giving Up What You No Longer Need

Changing user is one way to step down. A program can also give up **kinds of work**. A web server that only reads files has no business starting other programs, and if a stranger takes control of it, the kernel should still refuse.

**OpenBSD** has two calls for this. `unveil` names the parts of the file system the program may see; the rest might as well not exist. `pledge` lists the kinds of work it will still do, such as `stdio` or `rpath` (reading files by name). A promise can be given up and never taken back. A program that breaks one is killed, with a signal it cannot catch.

```c
#include <unistd.h>
void lock_down(void)
{
    unveil("/var/www", "r");         /* unchecked */
    unveil(NULL, NULL);              /* no more changes */
    pledge("stdio rpath", NULL);     /* unchecked: did it happen? */
}
```

A misspelled path or promise makes the call fail, and a program that does not look carries on with everything it had. libc4 returns a result, which must be matched.

```c4
define lock_down() {
    match (unveil("/var/www", "r")) {
        Ok        => {},
        Failed(e) => die(e),
    }
    match (unveil_done()) {
        Ok        => {},
        Failed(e) => die(e),
    }
    match (pledge("stdio rpath")) {
        Ok        => {},
        Failed(e) => die(e),
    }
}
```

Call them early: after the program has opened what it needs, and before it reads anything a stranger sent. libc4 provides these two where the system has them. Where it does not, using them is an error when you build, so nobody ships a program that only seems to be confined.

A program meant for several systems says what to do where the calls are missing. `defined()` asks whether a name exists, and `compt_when` reads both branches but looks up the names in only the one that applies. The dropped branch leaves nothing in the program.

```c4
compt_when (defined(pledge) and defined(unveil)) {
    define confine() {
        lock_down();                 // as above
    }
} else {
    define confine() {
        warn("running unconfined");  // or this system's own means
    }
}
```

**Where these come from.**

| Here | The precedent |
|---|---|
| account lookups that return your own copy | POSIX's `getpwnam_r` took the same step |
| one call to step down, groups first and user last | the order djb's `setuidgid` follows |
| `pledge` and `unveil` | OpenBSD, unchanged but for the results you must match |

<!-- web-nav-bot -->
---

[← Chapter 7 — Terminals and Devices](05-terminals.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 9 — Time and Waiting →](07-time.html)
<!-- /web-nav-bot -->
