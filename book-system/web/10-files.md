<!-- web-nav-top -->
[← Chapter 9 — Text In and Out: fmt and scan](09-fmt-scan.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 11 — Time, Events, Signals and Processes →](11-time-processes.html)

---
<!-- /web-nav-top -->

# Chapter 10 — Files and Temporary Files

*The problem: the obvious way to save a file can destroy it.*

## §10.1 — What Goes Wrong

Opening a file for writing empties it first. A crash before the new contents arrive leaves nothing. The usual cure is to write a second file and rename it over the first, and each step of the cure has its own trap: a guessable temporary name that another user can plant a link at, a rename that reaches the disk before the data does, and a directory entry that never reaches it at all.

## §10.2 — Where skalibs Stops

skalibs does this much better than libc: `openwritenclose` writes a uniquely named file beside the target and renames it into place, syncing the file if asked. It does not sync the directory, it does not use unnamed files where the kernel offers them, and syncing is an option a caller can forget.

## §10.3 — The C4 Way

```c4
match (create_temp(dir, "config")) {
    Failed(e) => report(e),
    Ok(t)     => {
        t.put(data);
        match (t.commit()) {
            Ok        => done(),
            Failed(e) => report(e),
        }
    },
}
```

The steps behind those lines:

1. The file is created **in the target's own directory**, so the final rename stays on one file system.
2. Where the system offers `O_TMPFILE` (a file with no name), it has none until it is complete, and no one can find or replace it. Elsewhere its name comes from the kernel's random source and it is opened only if it did not exist.
3. `commit` syncs the data, gives the file its name, and syncs the directory.
4. Replacing a file and refusing to replace one are different calls.

The temporary file is **linear**. A path that neither commits nor discards it does not compile, so a program cannot litter a directory by returning early.

## §10.4 — Directory Descriptors

Every path call takes an open directory and a name within it. A path string is re-read by the kernel on every call, and another process can change what it means between two of them. An open directory stays the same directory.

## §10.5 — Where Files Belong

Scratch files with no target go in `$XDG_RUNTIME_DIR`, which belongs to one user and is cleared at logout. Configuration, data, state and cache go where the XDG Base Directory rules put them. The library returns those directories as open descriptors, ready for the calls above.

Network file systems keep weaker promises than local disks about renaming and syncing. How the library reports that is still being worked out.

<!-- web-nav-bot -->
---

[← Chapter 9 — Text In and Out: fmt and scan](09-fmt-scan.html) | [Contents](./) | [PDF](../the-c4-programming-system.pdf) | [Repo Home](../../) | [Chapter 11 — Time, Events, Signals and Processes →](11-time-processes.html)
<!-- /web-nav-bot -->
