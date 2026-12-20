<!-- web-nav-top -->
[← Chapter 6 — Terminals and Devices](05-terminals.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 8 — Time and Waiting →](07-time.html)

---
<!-- /web-nav-top -->

# Chapter 7 — Users and Privilege

*The problem: a program that thinks it gave up its powers, and did not.*

## §7.1 — The Answer That Changes Under You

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

## §7.2 — Stepping Down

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

<!-- web-nav-bot -->
---

[← Chapter 6 — Terminals and Devices](05-terminals.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 8 — Time and Waiting →](07-time.html)
<!-- /web-nav-bot -->
