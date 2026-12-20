<!-- web-nav-top -->
[← Chapter 10 — Killing the Preprocessor: DCE, Comptime, and Hybrid Fexprs](10-comptime-fexprs.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 12 — The Representation Floor: Cooperative Inline Assembly →](12-inline-asm.html)

---
<!-- /web-nav-top -->

# Chapter 11 — The ABI: The Interface Travels With the Binary

*Footgun solved: Implicit declarations, header-vs-binary drift, and opaque FFI calling conventions (Footgun #5).*

In C, a `.h` header file and a compiled `.o` or `.a` binary have no enforceable bond between them. Recompile a library with a reordered struct field or an extra `#define` flag, forget to update one client's header, and the linker happily stitches the mismatched pieces together into silent memory corruption. JeanHeyd Meneide put it plainly in *To Save C, We Must Save ABI*: headers lie, dynamic linkers cannot check struct layouts, and stripping removes whatever debug notes were left behind.

C4 solves this at the object-file level: **the interface travels with the binary.**

To see why that matters, compare how Unix binaries used to work with how they work today. In 1979 Research Unix V7 on the PDP-11, compiled `.o` files used the flat `a.out` format: just raw code, raw data, and a tiny symbol table of 8-character names. The C compiler prepended a leading underscore `_` to every C function and library symbol (`printf` became `_printf`, leaving just 7 characters for your name) so C identifiers could not collide with assembly labels; callers pushed arguments right-to-left onto the stack, `r0` held the return value, and `r5` held the frame pointer (marking the current function's *stack frame*, the slice of stack memory holding its local variables and return address). Nothing in an `a.out` file recorded parameter types, struct layouts, or byte order, so one stale header silently corrupted the stack at runtime.

Modern Linux and BSD systems replaced `a.out` with **ELF** (Executable and Linkable Format). Instead of two flat blobs and 8-character names, ELF organizes an object file into arbitrarily many named, typed **sections** (`.text` for machine instructions, `.data` for mutable globals, `.rodata` for read-only constants, `.symtab` for long un-prefixed symbols with `LOCAL` vs. `GLOBAL` visibility), lets linkers discard unused code cleanly (`--gc-sections`), and crucially lets compilers attach **custom metadata sections** that linkers carry straight through to the finished library or program. C4 uses ELF's section model (and its Mach-O and PE/COFF counterparts) to bind verified interface truth directly to the compiled bits, ending header drift without breaking C compatibility.

## §11.1 — What the Language Promises

- **`pub` is the ABI boundary.** A `pub` function exports a plain C symbol under the platform's standard calling convention, so C callers, `dlsym`, `gdb`, `perf` and `LD_PRELOAD` work. Private items are the compiler's to arrange.
- **The interface travels with the binary.** Types, offsets, byte order, refinements and calling-convention slots are stored in a `.c4.iface` section and a matching sidecar file, with one hash for source compatibility and one for binary compatibility. A client reads the truth from the artifact, not from a header that may be stale.
- **A function's address is always its C entry**, even where an optional second body serves C4 callers.
- **The facts are queryable.** `c4 explain` prints registers, stack layout and padding, and C headers are generated from the same data.

```c4
pub define parse_port(h @PacketHeader) Port { return h.length; }
define internal_helper(x u32) u32 { return x + 1; }   // local symbol only
```

The full account (the two hashes, the dual body, mangling and versioning, the inspection tools) is the opening part of the companion book, *The C4 Programming System*, together with the runtime, the library and the debugger.

And notice what we just built. Once the compiler knows, persists, and exposes the exact memory address, byte layout, register assignment, calling convention, and callee-saved set of every variable and function in the program, **crossing from C4 down to raw CPU instructions stops being a blind leap over a brick wall.** The ABI metadata of this chapter is the exact foundation that makes Chapter 12's cooperative inline assembly possible.

<!-- web-nav-bot -->
---

[← Chapter 10 — Killing the Preprocessor: DCE, Comptime, and Hybrid Fexprs](10-comptime-fexprs.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 12 — The Representation Floor: Cooperative Inline Assembly →](12-inline-asm.html)
<!-- /web-nav-bot -->
