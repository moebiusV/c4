<!-- web-nav-top -->
[← Chapter 28 — Lineage: djb, skalibs, and What Changed](25-lineage.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Quick Reference Card: C4 on POSIX →](28-quick-reference.html)

---
<!-- /web-nav-top -->

# Conclusion: A System You Can See Into

*C4. No boilerplate. No Monad threading. The Haskell guys had their fun, but now C4 is done.*

Volume 1 asked for the portable assembler back. This volume asked for the rest of the workshop.

The first computers most programmers met were small enough to know completely. You could name every byte between the power switch and your program's first instruction. That knowledge was not nostalgia; it was what let people build reliable things. As machines grew, the knowledge was traded away a layer at a time: a startup file nobody reads, a helper call nobody wrote, a library whose errors nobody checks, a buffer that empties itself when it pleases.

C4's answer is not to shrink the machine back. It has many processors, a network and hostile strangers, and they are here to stay. The answer is to make each layer say what it is, arrive only when asked, and be replaceable when it does not suit. The compiler tells you what it calls. The linker tells you why something is there. A failed check tells you the value. A file is saved or it is not. And if you want nothing at all under your program, you may have nothing.

**If you are a student,** take a program you have written and ask these questions of it. What runs before `main`? What happens if the disk fills while you save? What does your program do with a number that is too large? You will find the answers in any system you use, and they will not all be comforting.

**If you are from 1979,** welcome. The machines are beyond anything you hoped for. The habits you brought with you, of knowing what your program does and paying for nothing you did not ask for, are needed here more than they were when you left.

<!-- web-nav-bot -->
---

[← Chapter 28 — Lineage: djb, skalibs, and What Changed](25-lineage.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Quick Reference Card: C4 on POSIX →](28-quick-reference.html)
<!-- /web-nav-bot -->
