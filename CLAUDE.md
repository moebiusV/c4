# CLAUDE.md — C4 Repository Instructions

## Scope

This repository currently holds the **C4 language specification (`spec/`) and HyperBNF grammars (`grammars/`)** — modeled on `9Frank`. Do not add ad-hoc C transpilers, unrelated Unix/C corpora, or sprawling status notes here. Later phases will wire the parsed AST directly to LLVM and to HyperBNF's `languages/` pipeline.

## Authority & Precedence

1. **Governing rule:** Standard C (modern PCC dialect), modified to fit the C4 specification. Where the spec is silent, C wins; where the spec speaks, it wins.
2. **Canonical specs:** [`spec/c4-v4.md`](spec/c4-v4.md) is the **single authoritative language specification**; [`spec/c4-system.md`](spec/c4-system.md) is its companion for the runtime, library, math, conversions and debugging. The chronological provenance record is kept privately, outside this public repository. Do not create further spec/status/TODO markdown files.
3. **Roadmap:** `ROADMAP.md` is the single roadmap file — update it in place rather than creating extra TODO/plan markdown files.
4. **Grammars:** All parsers in this repository are generated from HBNF grammars in `grammars/` (`hbnf grammars/c4-core.hbnf --backend=c`). Run `sh tests/check.sh` after any grammar change.
5. **License:** ISC (`LICENSE`).
