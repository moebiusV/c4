<!-- web-nav-top -->
[← Chapter 6 — Files and Temporary Files](04-files.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 8 — Users and Privilege →](06-users.html)

---
<!-- /web-nav-top -->

# Chapter 7 — Terminals and Devices

*The problem: a program changes your terminal and dies before changing it back.*

## §7.1 — The Shell That Stops Echoing

```c
#include <termios.h>
#include <unistd.h>
int ask_password(char *buf, size_t n)
{
    struct termios old, quiet;
    tcgetattr(0, &old);
    quiet = old;
    quiet.c_lflag &= ~(tcflag_t)ECHO;
    tcsetattr(0, TCSAFLUSH, &quiet);
    if (read(0, buf, n) <= 0) return -1;     /* echo stays off */
    tcsetattr(0, TCSAFLUSH, &old);
    return 0;
}
```

One early return and the user types blind. In C4 changing the mode gives you back the old one as a linear value, which must be restored on every path.

```c4
match (tty.echo_off()) {
    Failed(e)  => report(e),
    Ok(saved)  => {
        let line := tty.read_line();
        saved.restore();          // leave this out and it does not compile
        use_line(line);
    },
}
```

A program killed outright restores nothing, in any language. The check covers the paths your code can take.

## §7.2 — ioctl Takes Anything

`ioctl` is the trapdoor for everything a device can do that reading and writing cannot. Its third argument may be any pointer, or an integer, and nothing checks that it suits the request.

```c
#include <sys/ioctl.h>
int width(void)
{
    int w;                              /* wrong type */
    if (ioctl(1, TIOCGWINSZ, &w) < 0)   /* writes past w */
        return 80;
    return w;
}
```

libc4 gives each request its own function with its own types.

```c4
match (tty.window_size()) {
    Ok(size)  => wrap_at(size.columns),
    Failed(e) => wrap_at(80),
}
```

**Where these come from.**

| Here | The precedent |
|---|---|
| one typed function for each device request | POSIX did this for terminals with `tcsetattr`, and later `tcgetwinsize`; C4 does it for every request |

<!-- web-nav-bot -->
---

[← Chapter 6 — Files and Temporary Files](04-files.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 8 — Users and Privilege →](06-users.html)
<!-- /web-nav-bot -->
