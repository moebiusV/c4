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

**Where these come from.**

| Here | The precedent |
|---|---|
| byte order written in the type | it takes the place of djb's `uint16_pack_big` and its kin |
| one deadline for a whole exchange | djb's `iopause` |

<!-- web-nav-bot -->
---

[← Chapter 12 — Talking Between Processes](10-ipc.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 14 — Constant Databases, Trees and Random Numbers →](12-cdb-trees-random.html)
<!-- /web-nav-bot -->
