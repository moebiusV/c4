<!-- web-nav-top -->
[← Chapter 25 — Debugging](22-debugging.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 27 — One Format →](24-format.html)

---
<!-- /web-nav-top -->

# Chapter 26 — Building

*The problem: the tool that builds your program does not know what your program is made of.*

## §26.1 — What make Cannot See

```
prog: main.o buf.o
	cc -o prog main.o buf.o
main.o: main.c buf.h
	cc -c main.c
buf.o: buf.c
	cc -c buf.c
```

`buf.c` includes `buf.h`, and the last rule does not say so. Change a structure in the header and `buf.o` is not rebuilt. The program links, and two halves of it disagree about where the fields are.

`make` compares **timestamps**, the times files were last written. It believes what you told it and nothing more. A file restored from an archive with an old date, or a changed compiler flag, goes unnoticed, and the cure everyone learns is `make clean`.

**From 1979:** `make` was new, and a great advance on a shell script that compiled everything. Its rules are still a good way to say how one file comes from another.

## §26.2 — One Command

```
c4 build
```

A C4 source file already says what it is (`module`) and what it uses (`import`). The compiler reads those lines and knows the order. An ordinary program needs no build file at all.

For another machine, name it:

```
c4 build --target=aarch64-linux
```

With C4's own runtime, or none, that is the whole job: there is no second toolchain to install.

## §26.3 — When You Need a Build File

Generated sources, a C library to link, two programs from one tree: these need saying. The build file is written in C4 and run by the compiler, so there is no second language to learn. It describes **steps** and which steps need which; steps that do not need each other run at the same time.

```c4
define build(b @Build) {
    let lib  := b.library("buf", "buf.c4");
    let prog := b.program("prog", "main.c4");
    prog.needs(lib);
}
```

## §26.4 — Only What Changed

C compiles a file at a time. Fix one comparison in a file of two hundred functions and all two hundred are compiled again; touch a header and so is every file that includes it.

C4 works a **declaration** at a time, meaning one function or one piece of static storage. For each it remembers what it used: which types, which signatures, which constants, whose bodies were copied into it. After an edit it compiles the declarations that changed and those that depend on what changed, and patches them into the program already built.

```c4
define limit(n usize) usize {
    return min(n, 4096);     // was 1024
}
```

The signature is the same, so a caller is compiled again only if it had taken this body into its own. A build made this way must behave exactly like one made from nothing.

Zig does this, and so does C4.

## §26.5 — Remembering by Content

Each result is saved under a **hash**, a short fingerprint computed from everything that went into it: the source, the interfaces imported, the flags, the target and the compiler. If the fingerprint is one already seen, the result is reused. Dates play no part, so there is nothing for `make clean` to repair. The cache may be deleted at any time.

Three savings follow. A change that leaves a module's interface byte for byte the same does not recompile its users. Code that nothing refers to is not analyzed. A test whose program and inputs have not changed is not run again.

When it finishes, the build says what it rebuilt and why.

The ideas are borrowed from the build systems of Zig and Go.

**Where these come from.**

| Here | The precedent |
|---|---|
| one command and no build file | `go build` |
| a build file in the language itself | Zig's `build.zig` |
| test results remembered | `go test` |

<!-- web-nav-bot -->
---

[← Chapter 25 — Debugging](22-debugging.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 27 — One Format →](24-format.html)
<!-- /web-nav-bot -->
