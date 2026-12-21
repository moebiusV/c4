<!-- web-nav-top -->
[← Chapter 3 — Text In and Out: fmt and scan](02-fmt-scan.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 5 — Descriptors →](03-descriptors.html)

---
<!-- /web-nav-top -->

# Chapter 4 — Strings, Memory and Characters

*The rule: a length is never guessed.*

## §4.1 — Where the Zero Byte Leads

A C string is bytes up to the first zero. Its length is not written anywhere, and how much room it has is not written anywhere either.

```c
#include <string.h>
void greet(const char *name)
{
    char msg[16];
    strcpy(msg, "hello, ");
    strcat(msg, name);     /* writes as far as name goes */
}
```

A C4 string is a **slice**: an address and a length. A buffer that can grow up to a limit is written `[..N]u8`, and it knows both how full it is and how big.

```c4
define greet(name Text) {
    var msg [..16]byte utf8 := "hello, ";
    match (msg.append(name)) {
        Ok      => show(msg),
        NoRoom  => show_short(),
    }
}
```

## §4.2 — The str and mem Families

The `str` routines work on text ending in a zero byte: measure it, copy it, join it, compare it, search it, cut it up. The `mem` routines do the same to plain bytes, with a length you supply. The `n` variants, such as `strncpy`, were added to set limits, and each sets them its own way: `strncpy` may leave no terminating zero, while `strncat` counts only what it adds.

With slices the two families become one. Text is bytes that happen to be UTF-8, and both carry their length. There is nothing left for the `n` variants to do.

| C | C4 | What the types change |
|---|---|---|
| `strlen`, `strnlen` | `s.len`, `s.cnt` | stored, not searched for; `len` counts bytes, `cnt` characters |
| `strcpy`, `strncpy`, `strlcpy` | `dst.copy(src)` | no room is an answer; no unterminated result |
| `strcat`, `strncat`, `strlcat` | `dst.append(src)` | checked against the capacity in the type |
| `strcmp`, `strncmp`, `strcasecmp` | `a = b`, `compare` | a length check first; folding case is named |
| `strchr`, `strrchr`, `strstr`, `strpbrk` | `find`, `rfind` | returns a position or none, not a pointer to write through |
| `strspn`, `strcspn` | `take_while`, `position` | the set is a function, not another string |
| `strtok`, `strtok_r` | `split` | does not cut up your input, and keeps no hidden place |
| `strdup`, `strndup` | `s.copy(in arena(a))` | says where the copy lives |
| `memcpy`, `memmove` | `copy` | one call, correct when the two overlap |
| `memset`, `explicit_bzero` | `fill`, `wipe` | `wipe` may not be optimized away |
| `memcmp`, `memchr` | `a = b`, `find` | lengths included |

## §4.3 — The malloc Family

Four or five routines hand out memory and take it back. `malloc` takes a count of bytes and returns a pointer of no particular type; the program must compute the count, check the result, remember who owns the block, and free it exactly once. Each of those duties has its own well-known bug.

In C4 the duties belong to types. A value says where it lives, its owner frees it, and an **arena** lets many values be freed in one stroke, which is how much C code wanted to work all along.

| C | C4 | What the types change |
|---|---|---|
| `malloc` | `in heap`, `in arena(a)` | memory has a type, so the size cannot be miscalculated |
| `calloc` | the same, with an initializer | count times size cannot silently overflow |
| `realloc`, `reallocarray` | growth of `[..]T` | no old pointer left dangling: the compiler rejects holding one |
| `free` | end of the owner, or of the arena | freeing twice does not compile |
| `aligned_alloc`, `posix_memalign` | `align(N)` on the type | alignment is a property, not a second function |

A **growable** list may move when it grows, so C4 will not let you keep an address into it across a change. Keep the index.

## §4.4 — The ctype and wide-character Families

`ctype.h` asks what kind of character this is and changes its case. It was designed when a character was seven bits of ASCII. **Locales** came later, a program-wide setting that changes what these routines and the comparing routines mean, and `wchar_t` added a second kind of string beside the first, of a size that differs between systems.

`isalpha(c)` takes an `int`. Hand it a `char` holding an accented letter, which on many machines is negative, and the behavior is undefined. C4 has one kind of text, UTF-8, and one type for a single character.

| C | C4 | What the types change |
|---|---|---|
| `isalpha`, `isdigit`, `isalnum`, `isspace`, `isupper`, `islower`, `ispunct` | `b.is_alpha` and so on | takes a byte or a `codepoint`; every value has an answer |
| `toupper`, `tolower` | `upper`, `lower` | no hidden locale |
| `setlocale`, `strcoll`, `strxfrm` | a collation passed as a value | nothing global changes the meaning of a comparison |
| `mbstowcs`, `wcstombs`, `wchar_t` | `Text` and `codepoint` | text is UTF-8; a `codepoint` is 32 bits everywhere |

## §4.5 — Moving Over

```c
char path[256];
snprintf(path, sizeof path, "%s/%s", dir, name);   /* may be cut */
for (char *w = strtok(line, " "); w; w = strtok(NULL, " "))
    handle(w);                                     /* line is ruined */
```

```c4
var path [..256]byte utf8 := "";
match (path.append(dir, "/", name)) {
    Ok     => {},
    NoRoom => { return too_long(); },
}
for w in split(line, ' ') {
    handle(w);
}
```

**Watch for:**

- A string from C has no length yet. Measure it once, where it enters, and pass the slice from then on.
- A string going back to C needs its zero byte. Ask for a terminated copy at that boundary and nowhere else.
- `strtok` skips runs of separators. Decide whether you relied on that, and drop empty pieces if you did.
- Keep positions, not addresses, into anything that can grow.

**Where these come from.**

| Here | The precedent |
|---|---|
| a string that knows its length and its room | djb's `stralloc` |
| `wipe`, which may not be optimized away | `explicit_bzero`, from OpenBSD |
| UTF-8 as the one kind of text | Plan 9, where UTF-8 was designed; Go does this too |
| memory taken from a named arena | djb's `alloc` gives way to it; Zig also has you say where memory comes from |

<!-- web-nav-bot -->
---

[← Chapter 3 — Text In and Out: fmt and scan](02-fmt-scan.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 5 — Descriptors →](03-descriptors.html)
<!-- /web-nav-bot -->
