<!-- web-nav-top -->
[← Chapter 14 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Afterword: Open Questions →](16-open.html)

---
<!-- /web-nav-top -->

# Chapter 15 — Lineage: djb, skalibs, and What Changed

## §15.1 — djb's Code

Between the middle 1990s and about 2001, D. J. Bernstein wrote qmail, daemontools, cdb and djbdns, and with them a set of small routines that avoided stdio and most of libc: `stralloc`, `buffer`, `fmt` and `scan`, TAI time, `iopause`, `cdb`. They were never published as one library; each program carried its own copy. They declare their own integer types and have been still for a long time.

## §15.2 — skalibs

Laurent Bercot's skalibs is a maintained library, under the ISC license, that re-implements those interfaces on standard types and adds a great deal: deadlines on blocking calls, `selfpipe`, atomic file writing, AVL trees and pools, descriptor passing, spawning, hashes and random numbers, IPv6, and build-time system probing. Its documentation is in HTML.

## §15.3 — What C4 Changes

| In the originals | In libc4 |
|---|---|
| Failure returns that may be ignored | results that must be matched |
| Buffers and temporary files you must remember to finish | linear values |
| A global clock reading and program name | values |
| Macros for generic containers | generics |
| Buffer sizes chosen from constants | computed from the type |
| Scanners that wrap (djb) or stop short (skalibs) | a typed overflow result |
| 32-bit cdb offsets | 64-bit, with the old form readable |
| Similar integers for TAI, UTC and durations | distinct types |
| Close-on-exec on request | close-on-exec unless asked otherwise |
| Unkeyed hashing | keyed where strangers choose keys |
| No manual pages or fuzz tests in the source | both, from the first release |

## §15.4 — Improvements the Originals Could Take

Some of these need no new language. skalibs could sync the directory after renaming, use `O_TMPFILE` where it exists, offer a 64-bit cdb, key its hashes, report scanner overflow as its own outcome, and ship manual pages and fuzzers.

Whether libc4 should be written afresh in C4 from these designs, which is the proposal, or bind to skalibs, is still open.

<!-- web-nav-bot -->
---

[← Chapter 14 — Converting Between Numbers](14-conversions.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Afterword: Open Questions →](16-open.html)
<!-- /web-nav-bot -->
