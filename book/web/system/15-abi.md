<!-- web-nav-top -->
[← Chapter 14 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 16 — Modules, Concurrency, and Whole-Program Debuggability →](16-modules-concurrency-debug.html)

---
<!-- /web-nav-top -->

# Chapter 15 — The ABI: The Interface Travels With the Binary

*The problem: header files and binaries drift apart, and nothing checks them.*

Some words first. A compiler turns each source file into an **object file**, and a **linker** joins object files and libraries into a program. For that to work, both sides of every call must agree on where the arguments are put, where the result comes back and how each structure is laid out in memory. That agreement is the **ABI** (Application Binary Interface). The source-level promise, the names and types you write, is the **API**. C records the API in header files and records the ABI nowhere.

In C, a `.h` header file and a compiled `.o` or `.a` binary have no enforceable bond between them. Recompile a library with a reordered struct field or an extra `#define` flag, forget to update one client's header, and the linker happily stitches the mismatched pieces together into silent memory corruption. JeanHeyd Meneide put it plainly in *To Save C, We Must Save ABI*: headers lie, dynamic linkers cannot check struct layouts, and stripping removes whatever debug notes were left behind.

C4 solves this at the object-file level: **the interface travels with the binary.**

To see why that matters, compare how Unix binaries used to work with how they work today. In 1979 Research Unix V7 on the PDP-11, compiled `.o` files used the flat `a.out` format: just raw code, raw data, and a tiny symbol table of 8-character names. The C compiler prepended a leading underscore `_` to every C function and library symbol (`printf` became `_printf`, leaving just 7 characters for your name) so C identifiers could not collide with assembly labels; callers pushed arguments right-to-left onto the stack, `r0` held the return value, and `r5` held the frame pointer (marking the current function's *stack frame*, the slice of stack memory holding its local variables and return address). Nothing in an `a.out` file recorded parameter types, struct layouts, or byte order, so one stale header silently corrupted the stack at runtime.

Modern Linux and BSD systems replaced `a.out` with **ELF** (Executable and Linkable Format). Instead of two flat blobs and 8-character names, ELF organizes an object file into arbitrarily many named, typed **sections** (`.text` for machine instructions, `.data` for mutable globals, `.rodata` for read-only constants, `.symtab` for long un-prefixed symbols with `LOCAL` vs. `GLOBAL` visibility), lets linkers discard unused code cleanly (`--gc-sections`), and crucially lets compilers attach **custom metadata sections** that linkers carry straight through to the finished library or program. C4 uses ELF's section model (and its Mach-O and PE/COFF counterparts) to bind verified interface truth directly to the compiled bits, ending header drift without breaking C compatibility.

Between the two, AT&T's System V replaced `a.out` with **COFF** (Common Object File Format). COFF lives on in Windows, whose **PE** (Portable Executable) format is COFF with a longer header. In front of it sits a small DOS program, so that DOS, handed a Windows program, can say that it cannot run it.

**Java** is a pun on COFF(ee), and the joke is obvious to any Unix beard from the old days. James Gosling, who made Java, was an old Unix hand at Sun. The essence of Java is not the language. Java is meant to be a universal executable with a runtime attached. The compiled **bytecode** (instructions for an imaginary processor, which every real one can carry out) *is* the format, and a Java program is that compiled bytecode. Even the **JAR** is just a Java archive, kin to what `ar` and `cpio` make. And Java and COFF have four letters each, in keeping with ELF and `a.out`: short names, a habit from the days of small machines like the PDP-11.

## §15.1 — What Goes Wrong Without a Recorded ABI

Here is the failure in full. A library defines a structure and a function; a program uses them.

```c
/* config.h, version 1 */
struct config { int port; int workers; };
void load(struct config *c);
```

Version 2 adds a field at the front, and the library is rebuilt. The program is not.

```c
/* config.h, version 2 */
struct config { long flags; int port; int workers; };
void load(struct config *c);
```

The program still reserves 8 bytes for the structure. The library now writes 16. The extra bytes land on whatever the program kept next to it, perhaps another variable, perhaps the address the function was to return to. The linker is satisfied, because it compares names only, and the name `load` has not changed. The crash comes later and somewhere else.

In C4 the size and layout of `Config` are part of what the program was compiled against, and part of what the library says it provides:

```c4
pub struct Config {
    flags   u64;
    port    u16;
    workers u16;
}
pub define load(c @Config) {
    c.port := 8080;
}
```

When the two disagree, the link stops and names the structure and both sizes. **From 1979:** you avoided this by rebuilding everything, which took minutes. Nobody can rebuild every library on a modern system.

## §15.2 — A Structure, Byte by Byte

The mismatch is possible because a structure is more than its list of fields. Why should a structure have a layout anyone needs to record? Because the compiler adds **padding**, unused bytes that put each field at an address the processor likes.

```c
struct record {
    char     tag;     /* offset 0, then 3 bytes of padding */
    uint32_t length;  /* offset 4                          */
    char     kind;    /* offset 8, then 3 bytes of padding */
};                    /* sizeof is 12, not 6               */
```

Nothing in the source says so. Reorder the fields and the size changes to 8. Send the structure over a network and the padding goes with it, holding whatever was in memory before, which has leaked passwords. In C4 the layout can be asked for, and can be stated:

```c4
pub struct Record {
    tag    u8;
    kind   u8;
    length u32 be;
}
```

`u32 be` fixes the byte order as well. `c4 explain` prints each offset and each padding byte.

## §15.3 — When a Structure Changes

The commonest way to break a binary interface is the smallest edit: add one member.

```c
struct conn {
    int  fd;
    long bytes;          /* new: int flags; goes above this line */
};
extern struct conn table[64];
```

Every object file that reads `bytes` has its **offset**, its distance in bytes from the start of the structure, written into the instructions. `table` changes size too. Rebuild one of those files and not another, and the program links without complaint and reads the wrong bytes. `make` rebuilds what your rules mention, and the rules are written by hand.

C4 keeps a **dependency graph**, a record on disk of which declaration uses which: who reads this member, who takes the size of that type, who refers to this variable, who copied that function's body into its own. Redefine a `struct` or a variable and the compiler follows the arrows and recompiles everything at the far end of them, and nothing else.

```c4
struct Conn {
    fd    i32;
    flags u32;           // new
    bytes u64;
}
var table [64]Conn := zeroed;
```

No rule was written and none can be forgotten. A program built by someone else is beyond your graph; for that there is the recorded interface below, which refuses the mismatch instead of running it. Chapter 23 tells the rest of the story.

## §15.4 — Default C Linkage and Content-Addressed Interface Sections

C4 is designed as a drop-in partner to C with zero surprising optimizations:
- **Default `extern "C"` linkage:** The `pub`/private visibility line *is* the ABI boundary. Every `pub` function exports a plain C symbol using the platform's standard psABI (processor-specific Application Binary Interface, such as System V AMD64 on Linux/BSD), so C callers, `dlsym` (runtime dynamic symbol lookup), `LD_PRELOAD` (overriding shared-library functions at launch time), `gdb`, and `perf` work out of the box. Private items have internal linkage owned entirely by the compiler.
- **Byte-identical standalone and embedded interface sections:** Every compilation unit emits a content-addressed interface artifact both as a standalone sidecar file (surviving Linux distro `strip`, learning from Rust's `.rmeta` experience) and inside a custom binary section:
  - **ELF** (Linux/BSD): `.c4.iface`
  - **Mach-O** (macOS): `__C4,__abi` (within Mach-O's 16-byte section name limit)
  - **PE/COFF** (Windows): `.c4abi` (within PE's 8-byte image section limit)

Because the artifact carries exact types, field offsets, byte order, refinements, constant values, rounding modes, and calling-convention slots, a C4 compiler linking against a C4 library reads the authoritative truth straight from the artifact instead of trusting a stale hand-maintained header:

```c
// Standard C: net.h and net.c live apart and drift silently
/* net.h: */ uint16_t parse_port(struct hdr *h); /* stale! */
/* net.c: */ uint32_t parse_port(struct hdr *h) { ... }
```
```c4
// C4: `pub` exports plain C symbol; .c4.iface binds ABI truth
pub define parse_port(h @PacketHeader) Port { return h.length; }
define internal_helper(x u32) u32 { ... } // ELF LOCAL only
```

## §15.5 — The Two-Hash Verification Split

Every exported item in `.c4.iface` carries **two distinct content hashes**:
1. **Source-interface hash:** Covers C4-level semantics (types, refinement predicates, linearity, effects, constant values, rounding modes). Checked at module compile time.
2. **Lowered-ABI hash:** Covers machine-level lowering (exact register assignments, stack frame offsets, alignment, `sret` hidden pointers, the extra pointer argument compilers secretly pass when a returned struct is too large for CPU registers, and psABI rules). Checked at link time.

Splitting the two hashes cleanly separates source compatibility from binary compatibility. Editing a hidden field inside a `pub opaque struct` (Chapter 16) changes the lowered-ABI hash (signaling clients to recompile) without changing the source-interface hash (requiring zero source edits).

## §15.6 — Opt-In Dual-Body Compilation in Private Sections

The platform C psABI is designed for compatibility, not for passing fat slices, `tunion` payloads, or multi-return tuples in registers. Yet silently replacing C's calling convention breaks C callers and pollutes standard symbol tables.

C4 solves both cleanly via **opt-in dual-body compilation**:
- **Default:** Emit a single body following the standard C psABI.
- **Opt-in build flag:** Whenever a `pub` function's C4 lowering hash differs from its C psABI lowering hash (aggregates, multiple returns, tagged unions), the compiler emits a **second full body** (never a thunk wrapper, a tiny trampoline function that shuffles arguments and jumps to the real body, so the C body writes directly into the caller's `sret` buffer without an extra copy).
- **Private sections only:** Fast-path symbols live exclusively in **`.c4.symtab`**, and fast-path machine code lives exclusively in **`.text.c4.*`**. Standard `.symtab` and `.dynsym` contain **only the C symbol**, so `nm`, `objdump`, and standard linkers see a 100% ordinary C object.
- **Free garbage collection:** On a C-only link, standard `--gc-sections` automatically drops every unused `.text.c4.*` body.
- **Preserves `LD_PRELOAD`:** Fast-path calls never cross a dynamic `.so` boundary (static/private linking only), so dynamic symbol interposition is never bypassed.
- **Debugger visibility:** DWARF (the standard debugging-information format read by `gdb`, `addr2line`, and `perf`) `DW_TAG_subprogram` entries (`low_pc` / `high_pc`) name fast-path frames without polluting `.symtab`.

## §15.7 — Function Identity, Sidecar Mangling, and Alias Versioning

Three small rules keep linking simple and predictable:
- **Function address is always the C entry:** Taking `aes.encrypt` (its bare function address) in C4 and calling `dlsym(h, "aes.encrypt")` in C always produce the exact same address. Indirect calls, `dyn` dispatch, C callbacks, and `setjmp` (C's non-local jump across stack frames) use the C entry unconditionally, eliminating pointer-identity bugs with zero thunks.
- **Readable sidecar mangling:** Plain C exports have bare names. Where monomorphization or internal module paths require disambiguation, C4 uses readable fixed-width discriminators (`crypto.aes.encrypt$7f3a91c2`) demangled via sidecar lookup rather than unreadable Itanium C++ substitution tables.
- **Per-artifact ABI, `abi(stable)`, and `is` aliases:** Lowering is per-artifact data (recompile freely and let the linker reconcile), with `abi(stable)` epochs available for drop-in `.so` upgrades. Transparent symbol aliasing uses the existing `is` keyword (`pub maxabs is __maxabs_v1`), implementing WG14 N2901 `_Alias` with zero new syntax:

```c
// Standard C: alias attr or wrapper thunk + untyped libffi FFI
double maxabs(const double *xs, size_t n)
    __attribute__((alias("__maxabs_v1")));
void register_cb(ffi_cif *cif, void (*fn)(void), void *ud);
```
```c4
// C4: `is` alias versioning + direct callbacks (no libffi)
pub abi(stable) define __maxabs_v1(xs []f64) f64 { ... }
pub maxabs is __maxabs_v1;     // plain C symbol; zero thunk!

pub define register_lisp_cb(cb define(i64, *u8) i64) {
    let raw_addr usize := cb as usize; // explicit view event
    install_callback(raw_addr);
}
```

## §15.8 — Header Emission, Inspection Tooling, and the Bridge to Assembly

Because `.c4.iface` is a persisted, machine-readable build artifact rather than a transient compiler pass, four tools fall straight out of it:
1. **C header emission:** The compiler generates `.h` headers for C consumers directly from `.c4.iface` (using `c4_*` prefixes to avoid POSIX `*_t` collisions, emitting `_Static_assert` checks on `sizeof` and `offsetof` for every struct, unit comments, and rescale/rounding C helpers):
   ```c
   /* Auto-generated from libnet.a (.c4.iface): DO NOT EDIT */
   typedef struct c4_packet_header {
       uint8_t  version;
       uint8_t  flags;
       uint16_t length;   /* wire: u16 be */
   } c4_packet_header;
   _Static_assert(sizeof(c4_packet_header) == 4, "ABI size");
   _Static_assert(offsetof(c4_packet_header, length) == 2,
                  "ABI offset mismatch");
   ```
2. **`c4 explain fn foo`:** Queries the persisted artifact to print exact parameter registers, stack slots, `sret` buffers, callee-saved registers, frame offsets, explicit padding bytes, which psABI rule fired, DCE regions, and combinator fusion results:
   ```text
   $ c4 explain fn parse_packet
   symbol:    parse_packet  (extern "C", SysV AMD64 psABI)
   src-hash:  0x9a41e0c2   abi-hash: 0x3b77d410
   params:    raw    ([]u8)  -> rdi (ptr), rsi (len)
              limit  (usize) -> rdx
   return:    ParseResult    -> sret in rcx (24B, 2B pad @ +2)
   clobbers:  rax rcx rdx rsi rdi r8-r11
   dual-body: .text.c4.parse_packet (rax/rdx/r8; static callers)
   ```
3. **`c4 abi-diff old new`:** Diffs two compiled binaries directly from first-class ABI metadata rather than guessing from stripped DWARF:
   ```text
   $ c4 abi-diff libnet-1.0.a libnet-1.1.a
   struct inode (pub opaque):
     src-hash: UNCHANGED (0x44c19002) -> no client edits needed
     abi-hash: CHANGED   (0x1102a8f0 -> 0x88ef3019)
               sizeof 64B -> 72B (+8B private tail)
     action:   recompile static clients; bump SONAME for .so
   ```
4. **Inverse ABI-to-C4 tool and pluggable DWARF foreign-`.o` extractor:** Generates C4 declarations matching an unheadered C or Fortran/LAPACK library, feeding foreign object files into the exact same interface machinery.

## §15.9 — The ABI and the System

Two facts from the later chapters belong in the interface artifact. Each artifact records its **runtime profile** (whether it needs C4's runtime, C's, or none; Chapter 20), and linking artifacts whose profiles cannot be combined fails with a message that names both. And every entry point in c4rt and libc4 follows the rules of this chapter: a plain C symbol, callable from C, with a generated header. The library has no private back door into the compiler.

<!-- web-nav-bot -->
---

[← Chapter 14 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 16 — Modules, Concurrency, and Whole-Program Debuggability →](16-modules-concurrency-debug.html)
<!-- /web-nav-bot -->
