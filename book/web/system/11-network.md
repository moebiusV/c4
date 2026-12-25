<!-- web-nav-top -->
[← Chapter 12 — Talking Between Processes](10-ipc.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 14 — Constant Databases, Trees and Random Numbers →](12-cdb-trees-random.html)

---
<!-- /web-nav-top -->

# Chapter 13 — The Network

*The problem: the network agrees on a byte order, and your machine may not share it.*

## §13.1 — Port 20480

The network sends the big end of a number first. Most machines store the little end first. C asks you to convert by hand.

```c
#include <netinet/in.h>
void set_port(struct sockaddr_in *a)
{
    a->sin_port = 80;              /* listens on 20480 */
    a->sin_port = htons(80);       /* what was meant */
}
```

Both compile. C4 writes the byte order into the type, as Volume 1 does for disk and wire formats, so the conversion cannot be left out.

```c4
struct Endpoint {
    address u32 be;
    port    u16 be;
}
var web := (Endpoint){ .address: 0, .port: 80 };   // stored big end first
```

## §13.2 — Names to Addresses

C's older call, `gethostbyname`, returns static storage and knows nothing of newer addresses. Its replacement, `getaddrinfo`, returns a chain you must remember to free, and reports errors by a scheme of its own.

```c4
match (net.resolve(host, in arena(a))) {
    Addresses(list) => connect_first(list, limit),
    NoSuchName      => refuse(host),
    Failed(e)       => report(e),
}
```

The list lives in your arena and goes when the arena goes.

## §13.3 — Nothing Waits for Ever

A plain `connect` or `read` may wait longer than your user will. In libc4 every call that can block takes a deadline, the same one for the whole exchange. Sockets themselves, and the protocols over them, are the kernel's and are not changed.

## §13.4 — Five Bugs Gone in One Handler

Put byte order, typed errors, linear descriptors, arenas, and deadlines into one small TCP handler:

```c4
pub struct Endpoint {
    address u32 be;
    port    u16 be;
}

pub tunion Reply {
    Sent(usize);
    TimedOut;
    Closed;
    Failed(NetError);
}

pub define send_banner(host Text, port u16 be, deadline Tai, a @Arena) Reply {
    let list := match net.resolve(host, in arena(a)) {
        Addresses(xs) => xs,
        NoSuchName    => return Reply.Failed(NetError.NoHost),
        Failed(e)     => return Reply.Failed(e),
    };
    match net.connect_first(list, port, deadline) {
        TimedOut  => return Reply.TimedOut,
        Failed(e) => return Reply.Failed(e),
        Ok(sock)  => {
            let res := match sock.write_all("ready\n", deadline) {
                Ok                 => Reply.Sent(6),
                Failed(BrokenPipe) => Reply.Closed,
                Failed(e)          => Reply.Failed(e),
            };
            sock.close();          // linear Fd: omitting is a compile error
            return res;
        },
    }
}
```

Five classic POSIX networking bugs vanish in one screen:
1. **Host/network byte-order mix-up (port 20480):** `port` is `u16 be` from caller to socket struct.
2. **Leaked `addrinfo` or static `hostent` race:** `list` lives in the caller's arena and vanishes with it.
3. **Hung socket blocking forever:** one absolute `deadline` governs both `connect_first` and `write_all`.
4. **Silent `SIGPIPE` process death or ignored short write:** `write_all` finishes short transfers and returns `Failed(BrokenPipe)` as data.
5. **Leaked socket descriptor on early exit:** `sock` is a linear `Fd`, so every branch must close or pass it on.

**Where these come from.**

| Here | The precedent |
|---|---|
| byte order written in the type | it takes the place of djb's `uint16_pack_big` and its kin |
| one deadline for a whole exchange | djb's `iopause` |

Next, Chapter 14 turns from the wire to what your server stores and searches: constant databases, red-black trees, sorting, hashing, and randomness.

<!-- web-nav-bot -->
---

[← Chapter 12 — Talking Between Processes](10-ipc.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 14 — Constant Databases, Trees and Random Numbers →](12-cdb-trees-random.html)
<!-- /web-nav-bot -->
