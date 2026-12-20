<!-- web-nav-top -->
[Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 1 — The ABI: The Interface Travels With the Binary →](01-abi.html)

---
<!-- /web-nav-top -->

# Introduction: The Other Half of the System

A programming language is the part you type. A programming *system* is everything you rely on once you have typed it: the binary interface that lets one compiled file call another, the code that runs before your `main`, the helper routines the compiler calls behind your back, the library you call on purpose, and the tools that tell you what went wrong.

C got the language mostly right and grew the rest by accident. Its library still carries `gets`-era habits: errors returned in a global variable, numbers parsed with no way to say they did not fit, a format-string interpreter for printing, temporary files that can be guessed. Its runtime does work you never asked for and hides it in libraries you never named.

C4 starts from four requirements:

1. **The C library done right, and the C runtime done right.** Not wrappers around the old ones.
2. **No conflict with C.** C4 code links beside C's startup code and C's library, and nothing collides.
3. **No runtime at all, when you ask for none,** as an Ada program can be built.
4. **A small language and a large library.** As in early C, what can be a routine is a routine. No quaternions used, none paid for.

Three words are kept apart throughout this book. **crt0** is the startup code, from the kernel's entry point to your `main` and back out. **c4rt** holds the helper routines the compiler calls for you. **libc4** holds the routines you call yourself.

The notation stays comfortable while this happens, because C4 lets syntax be **sugar**: a second way of writing a function call. Multiplying two quaternions looks like multiplication and is a call, resolved at compile time, shown by `c4 explain`, and linked only if it is there.

This book is the companion of *The C4 Programming Language*. It assumes the language: the five type axes, `tunion` and `match`, refinements, and storage brackets such as `[..32]u8`. It is a design book, written ahead of the implementation. Every library call name in it is a working name (details tbd), and the few choices still open are collected near the end.

<!-- web-nav-bot -->
---

[Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 1 — The ABI: The Interface Travels With the Binary →](01-abi.html)
<!-- /web-nav-bot -->
