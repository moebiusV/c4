<!-- web-nav-top -->
[← The Two Volumes](contents.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 2 — libc4: Errors and Buffers →](01-errors-buffers.html)

---
<!-- /web-nav-top -->

# Introduction: The Other Half of the System

You can write C4. Now you want to run something.

Volume 1 asked for the portable assembler back. This volume asks for the rest of the workshop.

A programming **language** is the part you type. A programming **system** is everything you lean on once you have typed it: the tool that turns your text into a program, the agreement that lets one compiled piece call another, the code that runs before your first line, the library you call for files and time and numbers, and the tools that tell you what went wrong. A first course calls all of this "the computer". A working programmer spends more hours in it than in the language.

This volume is written for the same two readers as the first.

**If you are in your first year of computer science,** you have probably written `printf("hello\n")` and been told not to worry about where `printf` comes from. Here is where you get to worry. Each new word is explained where it first appears, and you need nothing beyond Volume 1 and a little C.

**If you have just arrived from 1979,** you know a system of admirable size: the V7 kernel, a C library you could read in an afternoon, `crt0.s` in a few lines of PDP-11 assembly, and programs that fit in 64 kilobytes because they had to. Much has happened. Machines have many processors. Files hold more bytes than your disks did, many times over. Programs are assembled from libraries at the moment they start. Text is no longer ASCII. Strangers can send your program input from the other side of the world, and some of them mean it harm. Each chapter says what changed, and what should have changed and did not.

## Four promises

1. **The C library done right, and the C runtime done right.** Not another coat of paint on the old ones.
2. **No quarrel with C.** C4 code links beside C's startup code and C's library.
3. **No runtime at all, when you ask for none,** as programmers of the Ada language can.
4. **A small language and a large library.** As in early C, what can be a routine is a routine. You pay for what you use and for nothing else.

## What a definition leaves out

It is easy to write a definition of a language that looks complete and cannot run. The famous one is Lisp's: half a page in the Lisp 1.5 manual, Lisp written in Lisp, which Alan Kay called the "Maxwell's Equations of Software". Kragen Sitaker translated it into a low-level language and reported, in the notes to his tiny language StoneKnifeForth, that "about half of the code is devoted to things outside of the scope of the metacircular interpreter". His list has memory management, the order in which arguments are evaluated, control flow, how atoms and pairs are represented, parsing, type testing, calls and returns, tail calls and the scope of names. A definition written in the thing it defines can pass over every one of them, because the reader is assumed to have them already. His answer was a compiler written in its own language, which cannot pass over them: it has to produce the code.

The same holds for any language specification. It must say what it takes to run on real hardware, under a real operating system, with everything else that surrounds a program: how values lie in memory, how functions call each other, what happens before `main` and after it, what a signal does, what the linker is owed. Volume 1 defines C4 by its grammar, which settles what may be written. This volume is about the rest.

The grammar teaches the same lesson in a small way. HyperBNF succeeds where a purely context-free notation fails because it can describe the context too, and keeps the context-free grammars as the easy part of what it does. A definition that leaves the surroundings out is short only until somebody has to build it.

## Three names to keep apart

**crt0** (C runtime, object zero: an old Unix name) is the startup code, from the moment the kernel hands over control to your `main`, and back out again. **c4rt** is the set of helper routines that the compiler calls on your behalf, the ones you never wrote a call to. **libc4** is the library you call on purpose.

## Your C books still apply

C4 is C, brought up to date. What you know about Unix and about C is still true, and the good books about them are still good. This one goes on top of them. It says what C4 changes or adds. **Where it says nothing, do it the C way.**

Nothing is taken from you. libc4 lets you do everything the C library does, with C4's own tools to keep it safe and correct. Where C already had the right method, libc4 keeps it.

## The order of the book

It begins with one question, how source code becomes a running program, and the answer is the thread the rest hangs on. Then comes the system, where a working program lives: errors and output, descriptors and files, terminals and users, time, signals, other programs and the network. Each chapter shows only what C4 changes; where the Unix call is already right, it is left alone and not explained again. Then it goes underneath again, to the binary interface, the startup code, the runtime and the tools.

The main functions of the C library and `libm` are all here. A chapter that answers for some of them has a table headed **From C's Library**: the C name, what you write in C4, and what the types change. To find a function, find its job.

This is also a book for moving C to C4. Where a C interface has been replaced by a better one, **Moving Over** shows the old code, the new, and what to watch for, and Chapter 18 shows how to translate a whole program, C of any age, and improve it without ever breaking it.

<!-- web-nav-bot -->
---

[← The Two Volumes](contents.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 2 — libc4: Errors and Buffers →](01-errors-buffers.html)
<!-- /web-nav-bot -->
