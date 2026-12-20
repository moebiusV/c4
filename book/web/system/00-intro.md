<!-- web-nav-top -->
[← The Two Volumes](contents.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 1 — The ABI: The Interface Travels With the Binary →](01-abi.html)

---
<!-- /web-nav-top -->

# Introduction: The Other Half of the System

You can write C4. Now you want to run something.

A programming **language** is the part you type. A programming **system** is everything you lean on once you have typed it: the tool that turns your text into a program, the agreement that lets one compiled piece call another, the code that runs before your first line, the library you call for files and time and numbers, and the tools that tell you what went wrong. A first course calls all of this "the computer". A working programmer spends more hours in it than in the language.

This volume is written for the same two readers as the first.

**If you are in your first year of computer science,** you have probably written `printf("hello\n")` and been told not to worry about where `printf` comes from. Here is where you get to worry. Each new word is explained where it first appears, and you need nothing beyond Volume 1 and a little C.

**If you have just arrived from 1979,** you know a system of admirable size: the V7 kernel, a C library you could read in an afternoon, `crt0.s` in a few lines of PDP-11 assembly, and programs that fit in 64 kilobytes because they had to. Much has happened. Machines have many processors. Files hold more bytes than your disks did, many times over. Programs are assembled from libraries at the moment they start. Text is no longer ASCII. Strangers can send your program input from the other side of the world, and some of them mean it harm. Each chapter says what changed, and what should have changed and did not.

## Four promises

1. **The C library done right, and the C runtime done right.** Not another coat of paint on the old ones.
2. **No quarrel with C.** C4 code links beside C's startup code and C's library.
3. **No runtime at all, when you ask for none,** as programmers of the Ada language can.
4. **A small language and a large library.** As in early C, what can be a routine is a routine. You pay for what you use and for nothing else.

## Three names to keep apart

**crt0** (C runtime, object zero: an old Unix name) is the startup code, from the moment the kernel hands over control to your `main`, and back out again. **c4rt** is the set of helper routines that the compiler calls on your behalf, the ones you never wrote a call to. **libc4** is the library you call on purpose.

This is a design book, written ahead of the implementation. The names of the library calls in it are working names.

<!-- web-nav-bot -->
---

[← The Two Volumes](contents.html) | [Contents](./) | [PDF](../../learning-c4-system-programming.pdf) | [Repo Home](../../../) | [Chapter 1 — The ABI: The Interface Travels With the Binary →](01-abi.html)
<!-- /web-nav-bot -->
