# {{c:id22700}} — The Network

*The problem: the network agrees on a byte order, and your machine may not share it.*

## {{s:id22701}} — Port 20480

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

## {{s:id22702}} — Names to Addresses

C's older call, `gethostbyname`, returns static storage and knows nothing of newer addresses. Its replacement, `getaddrinfo`, returns a chain you must remember to free, and reports errors by a scheme of its own.

```c4
match (net.resolve(host, in arena(a))) {
    Addresses(list) => connect_first(list, limit),
    NoSuchName      => refuse(host),
    Failed(e)       => report(e),
}
```

The list lives in your arena and goes when the arena goes.

## {{s:id22703}} — Nothing Waits for Ever

A plain `connect` or `read` may wait longer than your user will. In libc4 every call that can block takes a deadline, the same one for the whole exchange. Sockets themselves, and the protocols over them, are the kernel's and are not changed.

**Where these come from.**

| Here | The precedent |
|---|---|
| byte order written in the type | it takes the place of djb's `uint16_pack_big` and its kin |
| one deadline for a whole exchange | djb's `iopause` |
