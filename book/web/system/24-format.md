<!-- web-nav-top -->
[← Chapter 23 — Building](23-build.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 25 — Lineage: djb, skalibs, and What Changed →](25-lineage.html)

---
<!-- /web-nav-top -->

# Chapter 24 — One Format

*The problem: every team argues about where the braces go, and every change carries the argument with it.*

## §24.1 — The Argument Nobody Wins

```c
int sum(int *v,int n){int s=0;
  for(int i=0;i<n;i++) s+=v[i];
      return s; }
```

```c
int
sum(int *v, int n)
{
    int s = 0;
    for (int i = 0; i < n; i++)
        s += v[i];
    return s;
}
```

The compiler sees one function. People see two, and when an editor turns one into the other the change history shows every line altered, hiding the one that mattered. Formatters for C exist, with dozens of settings, so the argument moves into the settings file.

Go ended it by shipping one formatter with no settings. C4 means to do the same:

```
c4 fmt
```

There is one layout. A difference between two versions is a difference in the program.

## §24.2 — The Grammar Prints What It Parses

The C4 compiler reads source with a parser generated from a **grammar**, a short description of which sequences of words make a program. The same description can be run the other way, from the parsed tree back to text. A new construct is formatted the day it can be parsed, because there is no second program to teach.

Two tests keep it honest. Formatting twice must give the same bytes as formatting once. The formatted file must parse to the same tree as the file you started with.

## §24.3 — Comments Must Survive

```c4
define sum(v []i32) i64 {
    var s i64 := 0;          // wide enough for any i32 slice in practice
    for x in v { s += x; }
    return s;
}
```

A compiler throws comments away; they mean nothing to the machine. A formatter must not. The grammar therefore has to carry each comment along with the line it belongs to. Today's core grammar skips them, so this comes first.

## §24.4 — Changing Old Code

Languages change. Once a tool can read a program and write it back without disturbing the rest, it can also make a repeated change for you: rename a library call, replace an old form with a new one.

```
c4 fix --diff      # show the changes
c4 fix             # make them
```

It leaves generated files alone; there the thing to fix is the generator. Like the build command, `c4 fmt` and `c4 fix` are a plan and not yet a ruling.

<!-- web-nav-bot -->
---

[← Chapter 23 — Building](23-build.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 25 — Lineage: djb, skalibs, and What Changed →](25-lineage.html)
<!-- /web-nav-bot -->
