<!-- web-nav-top -->
[← Chapter 1 — How Source Code Becomes a Running Program](14b-linking.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 20 — The ABI: The Interface Travels With the Binary →](15-abi.html)

---
<!-- /web-nav-top -->

# Chapter 19 — Binary Formats, Dynamic Linking, and Memory Protection

*The deeper road underneath Chapter 1: object formats, static versus dynamic linking, W^X, and loading C4 from other languages.*

## §19.1 — Libtool's .la Files

Look in a library directory and you may meet files ending in `.la`. They are not binaries at all. **Libtool**, a tool that hides how different systems build libraries, writes them, and they are plain text:

```text
# libsq.la - a libtool library file
dlname='libsq.so.0'
library_names='libsq.so.0.0.0 libsq.so.0 libsq.so'
old_library='libsq.a'
dependency_libs=''
current=0
libdir='/usr/local/lib'
```

The file says where the real libraries are (`.so` and `.a`), what else they need, and which version this is. Only libtool reads it. The linker never does.

## §19.2 — a.out, COFF and ELF

The bytes need a shape that the assembler, the linker and the kernel all understand. **`a.out` begat COFF, and COFF begat ELF** and, on the Windows side of the family, PE. Unix object files and programs have had three formats.

The first was **`a.out`**, short for "assembler output", still the name a C compiler gives a program when you give it none. In 1979, on the PDP-11 under Research Unix V7, it was as plain as a format can be: code, data and a small symbol table with names of eight characters. With the underscore that C put in front, seven of them were yours.

AT&T's System V replaced it with **COFF** (Common Object File Format), which allows named sections.

Modern Linux and BSD systems use **ELF** (Executable and Linkable Format). Instead of two flat blobs and short names, it has as many named, typed sections as you like (`.text`, `.data`, `.rodata` for constants, `.symtab` for symbols of any length, marked local or global). A linker can throw away sections nobody uses. And a compiler can add **sections of its own**, which the linker carries through to the finished library or program. One format serves for `.o`, `.so` and the program itself.

**Java** is a pun on COFF(ee), and the joke is obvious to any Unix beard from the old days. James Gosling, who made Java, was an old Unix hand at Sun. The essence of Java is not the language. Java is meant to be a universal executable with a runtime attached. The compiled **bytecode** (instructions for an imaginary processor, which every real one can carry out) *is* the format, and a Java program is that compiled bytecode. Even the **JAR** is just a Java archive, kin to what `ar` and `cpio` make. And Java and COFF have four letters each, in keeping with ELF and `a.out`: short names, a habit from the days of small machines like the PDP-11.

## §19.3 — The Cousins: PE and Mach-O

COFF lives on in Windows, whose **PE** (Portable Executable) format is COFF with a longer header. In front of it sits a small DOS program, so that DOS, handed a Windows program, can say that it cannot run it. Windows calls its shared libraries **DLLs**.

Apple's systems use **Mach-O**, named for the Mach kernel they grew from. It calls its shared libraries `.dylib`, and one file can carry code for several processors at once.

The vocabulary changes and the ideas do not: sections, symbols, relocations, a linker and a loader.

## §19.4 — Static and Dynamic Linking

With **static linking** every routine the program needs is copied into it. With **dynamic linking** the program records the names of shared libraries, and a **dynamic loader** (`ld.so`) finds them each time the program starts.

```text
$ cc -static main.o square.o -o stat   # about 800 kilobytes
$ cc main.o square.o -o prog           # about 16 kilobytes
$ ldd dyn                              # dyn: linked against libsq.so
  libsq.so => ./libsq.so
  libc.so.6 => /usr/lib/x86_64-linux-gnu/libc.so.6
  /lib64/ld-linux-x86-64.so.2
```

| | Static | Dynamic |
|---|---|---|
| Size on disk | larger | smaller |
| A fix to a library | relink every program | replace one file |
| Runs on another machine | usually, as it is | only if the libraries fit |
| Starting | nothing to find | libraries found and patched first |
| Replacing a function from outside | no | yes, with `LD_PRELOAD` |

The loader must fill holes too, and it would be wasteful to patch the instructions of a library that many programs share. So calls go through a small table of addresses, the **GOT** (Global Offset Table), by way of short stubs, the **PLT** (Procedure Linkage Table). Only the tables are written. The address of a function may be looked up on its first call (**lazy binding**) or all at the start.

`LD_PRELOAD` names a library to be searched before the others, which is how a debugging allocator is slipped under a program without rebuilding it.

C4 does not choose for you. The same source links either way.

## §19.5 — Why Plan 9 Has Only Static Linking

**Plan 9**, the system the makers of Unix built to follow it, has no shared libraries at all. They had seen them and said no.

Rob Pike recalled the first report from Sun on its shared libraries: with the X window library as the test, they made things bigger and slower and saved little disk space. Geoff Collyer added the rest. A program gets only the routines it calls, not the whole library. Copies of one program already share their instructions in memory. Memory is cheap. And dynamic libraries make a system more complex, slower and less safe.

What others do with plug-ins, Plan 9 mostly does with **file servers**: a separate program that offers its service as files, which any program in any language can open, read and write. Nothing has to be loaded into anybody.

It is a good answer where you control the whole system. Most of us do not.

## §19.6 — Position-Independent Code and PIE

A shared library cannot know where in memory it will be put. Its code must work anywhere, so it finds things by their distance from the current instruction and through the GOT. That is **position-independent code** (the `-fPIC` above).

A **PIE** (Position-Independent Executable) is a whole program built the same way. The system can then load it at a different address on every run, which is **address space layout randomization**: an attacker who has found a way to jump cannot know where to. A **static PIE** has both properties, all in one file and loadable anywhere. It relocates itself as its first act.

```text
$ file prog stat spie                  # trimmed
prog: ELF 64-bit LSB pie executable, dynamically linked
stat: ELF 64-bit LSB executable, statically linked
spie: ELF 64-bit LSB pie executable, static-pie linked
```

## §19.7 — Writable or Executable, Not Both

The loader gives each part of a program its permissions: code may be run and not changed; data may be changed and not run. The rule is called **W^X**, "write or execute". It defeats the oldest attack, which is to write instructions into a buffer and jump to them.

A **JIT** (just-in-time compiler) writes instructions while the program runs, and then runs them. It needs what W^X forbids, so it must write first and then change the permission, or ask for an exception. C4 compiles ahead of time and asks for neither. Even its `eval`, where a program needs it, is an interpreter, which reads instructions as data and writes none.

## §19.8 — Why a JIT Is Hard on OpenBSD

**OpenBSD** turns more of these protections on than most systems, and turns them on by default. Each one is one more thing a JIT must get past.

| OpenBSD does this | So a JIT |
|---|---|
| Refuses memory that is writable and executable, unless the program is marked `wxneeded` **and** sits on a file system mounted `wxallowed` | needs both permissions granted before it starts, or must switch each page from writable to executable |
| Makes most of a program's own mappings **immutable** (`mimmutable`) | cannot reopen them to patch the program's code; it must work in memory of its own |
| On some processors, makes code **execute-only** | cannot read existing code in order to copy or patch it |
| Requires an indirect jump to land on a marked instruction (**IBT** on x86-64, **BTI** on arm64) | must put the mark at every place its code can be jumped to |
| Registers where every **system call** is made, and kills a program that makes one from elsewhere | cannot generate a system call; its code must call the C library |

None of this makes a JIT impossible. It makes one that was written with other systems in mind fail, sometimes only when the program is moved to another disk.

C4 compiles ahead of time and meets none of these; even `eval` stays an interpreter.

## §19.9 — Use From Other Languages

A great many programs are written in languages that run inside another program: Python, Ruby, Lua, Java, the Lisps. The interpreter or virtual machine was built long before your program. It cannot link your library in. It can only load it **while running**, which is what `dlopen` and `dlsym` do: open a `.so`, then ask it for a name. That is the main reason dynamic loading is not going away.

It works with a plain C library today:

```text
$ python3 -c '
> from ctypes import CDLL
> print(CDLL("./libsq.so").square(7))'
49
```

The weak point is what the script does not say. It never stated what `square` takes or returns. Python guessed "whole number", and was lucky. For anything else someone writes the types out again, by hand, in the other language, and they drift from the library as headers do.

A C4 library is easier to use from outside:

- **Plain names.** A `pub` function is an ordinary C symbol, so anything that can call C can call it.
- **The types are in the library.** The `.c4.iface` section, also written as a file of its own, says what each function takes and returns and how each structure is laid out. A binding can be **generated** from it and checked against the very library it is loading.
- **More than C can say.** The record keeps units, allowed ranges and the choices of a `tunion`, so a binding can turn them into the other language's own checks and errors.
- **A header for everyone else.** Most languages already know how to read C declarations, and the compiler writes those from the same record.
- **Nothing to start up.** There is no garbage collector and no hidden initialisation to fight with the host's own.

A language that wants to use your work should not need you to describe it twice.

**Where these come from.**

| Here | The precedent |
|---|---|
| what C4 adds travels in extra sections of an ordinary object file | DWARF does the same for debuggers |
| static or dynamic, as you choose | both are kept: Unix's shared libraries and Plan 9's refusal of them each have their reasons |
| plain C names that any language can load | the C convention itself; `extern "C"` is C++'s name for asking for it |

With the formats and linking rules on the table, Chapter 20 shows how C4 puts the missing truth — every signature, layout, and hash — straight into the binary.

<!-- web-nav-bot -->
---

[← Chapter 1 — How Source Code Becomes a Running Program](14b-linking.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 20 — The ABI: The Interface Travels With the Binary →](15-abi.html)
<!-- /web-nav-bot -->
