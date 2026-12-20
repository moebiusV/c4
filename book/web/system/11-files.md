<!-- web-nav-top -->
[← Chapter 10 — Text In and Out: fmt and scan](10-fmt-scan.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 12 — Time, Events, Signals and Processes →](12-time-processes.html)

---
<!-- /web-nav-top -->

# Chapter 11 — Files and Temporary Files

*The problem: the obvious way to save a file can destroy it.*

## §11.1 — What Goes Wrong

Opening a file for writing empties it. If the program or the power fails before the new contents arrive, you have neither the old nor the new. The classic cure is to write a second file and **rename** it over the first, which happens all at once or not at all. The cure has its own traps.

Writing does not put data on the disk. The kernel keeps it in memory and writes it later. `fsync` says "now". Leave it out and the rename may reach the disk before the data does, and a power cut leaves a file with the right name and nothing in it. The **directory** (the list of names) needs the same treatment. And a temporary file with a guessable name invites another user to create that name first, as a **link** pointing somewhere you did not mean to write.

**From 1979:** you wrote `/tmp/sortXXXXX` with the process number in it. On a machine shared with friends, that was enough.

## §11.2 — Where skalibs Stops

skalibs does this far better than the C library: it writes a uniquely named file beside the target and renames it into place, syncing the file if asked. It does not sync the directory, it does not use Linux's unnamed files, and syncing is an option a caller can forget.

## §11.3 — The C4 Way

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

Behind those lines:

1. The file is made **in the target's own directory**, so the rename never crosses from one disk to another.
2. Where the system offers it (`O_TMPFILE`), the file has **no name at all** until it is finished, so nobody can find it or swap it. Elsewhere its name is drawn from the kernel's random numbers, and it is opened only if no such file exists.
3. `commit` syncs the data, gives the file its name, and syncs the directory.
4. "Replace the old file" and "fail if one exists" are different calls.

The temporary file is linear: a path through your function that neither commits nor discards it does not compile.

## §11.4 — Directories You Hold Open

Every call takes an open directory and a name inside it. A full path such as `/home/ann/x` is looked up afresh each time, and another program may change what it means between two calls. A directory you hold open stays the same directory.

## §11.5 — Where Files Belong

Short-lived files with no target go in the directory named by `XDG_RUNTIME_DIR`, private to one user and emptied at logout. Settings, data and caches go where the **XDG** rules (the Linux desktop's agreement about which directory holds what) put them, and the library hands you those directories already open.

Disks shared over a network keep weaker promises about renaming and syncing. How the library reports that is still being worked out.

<!-- web-nav-bot -->
---

[← Chapter 10 — Text In and Out: fmt and scan](10-fmt-scan.html) | [Contents](./) | [PDF](../../the-c4-programming-system.pdf) | [Repo Home](../../../) | [Chapter 12 — Time, Events, Signals and Processes →](12-time-processes.html)
<!-- /web-nav-bot -->
