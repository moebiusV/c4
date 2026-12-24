# C4 — Roadmap

> **Scope right now:** Specification and HyperBNF grammars only (modeled on `9Frank`). The AST will later be wired to LLVM for native compilation and to HyperBNF's `languages/` pipeline for source-to-source lowering to C99/C++, Rust, Zig, Ada, and other targets.
>
> **Governing Rule:** Treat C4 as an evolution of standard C — start from C (and `c99.hbnf`) and modify incrementally to fit the canonical specification ([`spec/c4-v4.md`](spec/c4-v4.md)).

---

## Phase 0 — Core C4 Spec & Executable HBNF Grammar *(Current)*

- [ ] Make the grammar the specification in fact (the author, 2026-12-23): every form in the spec and the books accepted by `grammars/`, and nothing else.
- [x] Consolidate the entire C4 design chronicle, restored §13 Linkage, disciplined early-C `tunion` overlays, and all May–December 2026 rulings into one canonical specification ([`spec/c4-v4.md`](spec/c4-v4.md)) and remove all superseded pre-v4 drafts.
- [x] Author initial Core C4 HBNF grammar ([`grammars/c4-core.hbnf`](grammars/c4-core.hbnf) + [`grammars/c4-core-words.hbnf`](grammars/c4-core-words.hbnf)) evolved directly from C99 with C4's settled precedence ladder, adjectives, `tunion` + `layout` overlays, `match`, `let`/`var`/`const`, `progn` blocks, and loops.
- [x] Settle the four load-bearing Phase-0 surface choices (mandatory `;`, C-derived `struct`/`union`/`enum`/`tunion` with Plan 9 anonymous headers, C-derived loops + `for...fold`/`for...yield`, and `(T){ ... }` compound-literal constructors).
- [x] Close the decision queue in [`spec/c4-v4.md` §18](spec/c4-v4.md#18-open-design-choices-compact-decision-queue) (2026-12-21).
- [ ] Grow `tests/` with positive and negative `.c4` test suites covering every rule in `spec/c4-v4.md` §4 (migrating golden expression tests from `faceparser`).

## Phase 1 — HBNF Integration (Sister Language First, Then Tier-2 AST)

- [x] Verify `grammars/c4-core.hbnf` generates clean parsers across C, Rust, Zig, and Ada via `hbnf` (verified with `hbnf --lint`, `gcc`, `rustc`, `gnatmake`, and `tests/check.sh`).
- [ ] Start Core C4 as a sister language in HyperBNF (`languages/c4/`) while HBNF finishes its flexible Parser IR, `layouts/`, and `languages/` rewrite backends.
- [ ] Define the canonical Core C4 AST (~20 core node kinds) shared between `c4` and `hbnf`.
- [ ] Build Core C4 → C99/C++ lowering (near-identity by design) and verify against `hbnf`'s C test suite.
- [ ] Once HBNF's `layouts/` and `languages/` are built over the Parser IR, insert Core C4 cleanly between layout-shaped Parser IR and target languages as HBNF's Tier-2 AST and default portable jet language (`%emit`, `%where`, `%bind`, `%action`, `%scan`).

- [ ] C to C4 translator (`spec/c4-system.md` S11): a rewrite-rules version of each C grammar that emits C4, for every dialect back to 1979, comments and indentation kept; Unix V7 first. Needs the grammar to keep comments. Preprocessor handling: HBNF's C grammars each include the preprocessor, which passes its tree directly to the C parser (details tbd).

## Phase 2 — Full C4 Specification (`c4.hbnf`)

- [ ] Extend `c4-core.hbnf` to full C4 (`grammars/c4.hbnf`):
  - **Disciplined early-C `tunion` overlays** (`layout { ... }` clauses): shared-prefix / common-header field access, arbitrary bit/byte-level tag placement, pointer-tag niches, NaN-boxing, sentinels, and in-place raw-memory/register overlays — recovering what V4–V6 C allowed in an undisciplined way, with verified layout and zero UB.
  - Refinement types (`where self in ...`, `else clamp` / `else exit` / `else fix`).
  - `□` compile-time evaluation & parse-don't-resolve `□if` / `□when` / `□for` / `□match`, and `◇` operatives.
  - Architecture-tagged inline `asm (arch) { ... } clobbers (...) else { ... }`.
  - Implicit generics (`where` constraints), `swap` linearity, views (`raw as @u16 be`), `try` / `erase`, and module/import system (`pub` opt-out).
  - **"Debuggable, not preventive" codebase graph queries** (`intrinsic.callers`/`callees`/`readers`/`writers`/`effects` backed by persisted compiler graph index).
- [ ] Write a formal conformance test suite paired with the specification.

## Phase 2a — The C4 System: Runtime and Library

- [x] Specify the runtime, library, math, conversions and debugging ([`spec/c4-system.md`](spec/c4-system.md)).
- [x] *Using C4 on a POSIX System*, Volume 2 of the books in [`book/`](book/), first draft.
- [ ] Volume 2: reorder, loosely, on the topic order of a classic UNIX systems-programming text: standard I/O, low-level I/O, files and directories, device control, users, time, signals, running programs, job control, interprocess communication, networking, the file system, the rest; then what lies under them (ABI, startup, c4rt, profiles) and the tools. Details tbd.
- [ ] c4rt and the `rt(none)` profile, with the symbol-table test (needs the Phase 3 backend).
- [ ] crt0 and the `rt(c)` and `rt(c4)` profiles, with the mixed C/C4 link tests.
- [ ] libc4: errors, buffers, `fmt`/`scan`, files and temporary files.
- [ ] libc4: time, events, signals, processes, cdb, trees, random.
- [ ] libc4: the math library and conversions; man pages and fuzzers with each module.
- [ ] Debugger support for the `.c4` sections: GDB and LLDB formatters generated from `.c4.iface` (S7.1; details tbd).
- [ ] Keep comments in the core grammar (needed by `c4 fmt`, S10).
- [ ] `in arena(a)` as a call argument in the core grammar (used by the books).
- [ ] Core grammar forms the books use and it does not yet accept: `for x in v`, `extern "c"`, `else clamp`, `atomic` with a memory order, `if` as an expression, `const x is …`, `compt_when` and the other `compt_` forms.
- [ ] `asm (arch) { … }` in the core grammar, and `define start()` as the entry point (S1.1).
- [ ] Special forms (spec §10.3): `operative` and `operand T` in the grammar, the loops written in the prelude over `asm`, the `asm (pcc|gcc|llvm)` tags, `hbnf { }`, and `decompile` (§12.3); details tbd.
- [ ] UTF-8 names and symbols in the grammar (spec §2.5; its `ALPHA` is ASCII only today), and the type-name lint; which characters may be in a name, and what the lint asks, details tbd.
- [ ] `sizeof()`, `typeof()` and `defined()` as functions in the grammar (§12.1).
- [ ] Recompile only the functions and static storage that changed (S9.1).
- [ ] `c4 build` (S9; modelled on Zig to begin with).
- [ ] `c4 fmt` and `c4 fix` (S10; details tbd).
- [ ] Embedded little languages: `printf` formats checked at compile time and grown toward Common Lisp's `format`; `regex { }`, `fmt { }` and `sql { }` blocks (§11.1; `sql { }` details tbd).
- [ ] String literals in the core grammar: `u"..."`, `"""..."""`, `r"..."`, `\N{...}` (§2.5).
- [ ] Deferred: look at the format languages of Python's `%` and `.format()` for anything worth taking.
- [ ] Automatic linting in `c4 build` and `c4 fmt`, from the HyperBNF grammar (S10; which checks: details tbd).

---

## Phase 3 — Semantic Front End & LLVM Backend

- [ ] Implement name resolution, type checking (separating physical representation adjectives from logical refinement constraints), exhaustiveness checking on `tunion`/`match`, and `□` compile-time evaluation.
- [ ] Wire the typed C4 AST directly to **LLVM** (LLVM IR / ORC JIT / `lld`), emitting native code without requiring C as an intermediary.
- [ ] Implement `--show-resolved` and `c4 explain` (transparency/discoverability tooling for representation and storage).
- [ ] Optional binary-section type metadata for headerless linking.
