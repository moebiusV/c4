<!-- web-nav-top -->
[← Chapter 5 — Descriptors](03-descriptors.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 7 — Terminals and Devices →](05-terminals.html)

---
<!-- /web-nav-top -->

# Chapter 6 — Files and Temporary Files

*The problem: the obvious way to save a file can destroy it.*

## §6.1 — What Goes Wrong

Opening a file for writing empties it. If the program or the power fails before the new contents arrive, you have neither the old nor the new. The classic cure is to write a second file and **rename** it over the first, which happens all at once or not at all. The cure has its own traps.

Writing does not put data on the disk. The kernel keeps it in memory and writes it later. `fsync` says "now". Leave it out and the rename may reach the disk before the data does, and a power cut leaves a file with the right name and nothing in it. The **directory** (the list of names) needs the same treatment. And a temporary file with a guessable name invites another user to create that name first, as a **link** pointing somewhere you did not mean to write.

**From 1979:** you wrote `/tmp/sortXXXXX` with the process number in it. On a machine shared with friends, that was enough.

## §6.2 — Saving Safely in C

Here is the careful version of saving a file in C. It is worth reading once to see how much there is to get right.

```c
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
int save(int dir, const char *p, size_t n)
{
    char tmp[] = "config.XXXXXX";
    int fd = mkstemp(tmp);
    if (fd < 0) return -1;
    if (write(fd, p, n) != (ssize_t)n) goto fail;
    if (fsync(fd) != 0) goto fail;
    if (close(fd) != 0) { unlink(tmp); return -1; }
    if (rename(tmp, "config") != 0) { unlink(tmp); return -1; }
    return fsync(dir);
fail:
    close(fd);
    unlink(tmp);
    return -1;
}
```

And it is still not right: the temporary file is made in the current directory, which is not necessarily the directory `dir`; a short write is treated as failure; and a signal that kills the program leaves `config.a8Qk2f` behind for ever. The C4 form in §6.4 has no room for the first mistake, and with an unnamed file none for the last.

## §6.3 — Where skalibs Stops

skalibs does this far better than the C library: it writes a uniquely named file beside the target and renames it into place, syncing the file if asked. It does not sync the directory, it does not use Linux's unnamed files, and syncing is an option a caller can forget.

## §6.4 — The C4 Way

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

## §6.5 — Look Before You Leap, and Fall

A second trap concerns the name of a file rather than its contents.

```c
#include <fcntl.h>
#include <unistd.h>
int open_if_allowed(const char *path)
{
    if (access(path, R_OK) != 0)     /* check ... */
        return -1;
    return open(path, O_RDONLY);     /* ... then use */
}
```

Between the two lines another user can replace the file with a link to one you may not read. The check was true of a different file. The name for this is **time of check to time of use**.

```c4
match (open_at(dir, name, Read)) {
    Ok(f)     => use_file(f),
    Failed(e) => report(e),
}
```

The rule is to ask once. Open the file, then ask questions of the open file, which cannot be exchanged for another. libc4 has no call that answers a question about a name for later use in opening it.

## §6.6 — Directories You Hold Open

Every call takes an open directory and a name inside it. A full path such as `/home/ann/x` is looked up afresh each time, and another program may change what it means between two calls. A directory you hold open stays the same directory.

## §6.7 — Where Files Belong

Short-lived files with no target go in the directory named by `XDG_RUNTIME_DIR`, private to one user and emptied at logout. Settings, data and caches go where the **XDG** rules (the Linux desktop's agreement about which directory holds what) put them, and the library hands you those directories already open.

Disks shared over a network keep weaker promises about renaming and syncing.

## §6.8 — The File and Directory Family

A second set of calls works on names rather than open files: rename, remove, make a directory, ask about a file, list what is in one. Each takes a path, and the system looks the path up afresh every time. Between one call and the next the thing behind a name can change, which is where most file attacks come from.

C4 holds the directory open and works relative to it, and treats a half-made file as something you must finish.

| C | C4 | What the types change |
|---|---|---|
| `rename`, `renameat` | `rename`, `rename_noreplace` | replacing and not replacing are different calls |
| `remove`, `unlink`, `rmdir`, `mkdir` | the same, relative to a `Dir` | no surprise from a changed working directory |
| `stat`, `lstat`, `fstat`, `access` | `stat` | file kind is a `tunion`, size and time have their own types |
| `tmpfile`, `tmpnam`, `mktemp`, `mkstemp` | `create_temp` | a linear value: commit or discard; no name to guess |
| `opendir`, `readdir`, `closedir` | `dir.entries` | each name is a counted string you may keep a copy of |
| `realpath`, `getcwd`, `chdir` | `Dir` values | results come in your buffer or arena, of any length |

## §6.9 — Moving Over

```c
snprintf(tmp, sizeof tmp, "%s.tmp", path);
FILE *f = fopen(tmp, "w");
fputs(data, f);
fclose(f);
rename(tmp, path);             /* not one of these is checked */
```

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

**Watch for:**

- Open the directory once and name files relative to it.
- `commit` waits for the disk. A program that rewrites thousands of files will feel it, and should say what it can afford to lose.
- A fixed temporary name that another program looks for is a protocol. Keep it on purpose or retire it on purpose.

**Where these come from.**

| Here | The precedent |
|---|---|
| write a second file, then rename it into place | the recipe of djb's programs and of skalibs' `openwritenclose`; C4 adds the unnamed file and the directory sync |
| the unnamed file, and renaming without replacing | Linux's `O_TMPFILE` and `RENAME_NOREPLACE` |
| directories held open | the `*at` calls of POSIX |

<!-- web-nav-bot -->
---

[← Chapter 5 — Descriptors](03-descriptors.html) | [Contents](./) | [PDF](../../using-c4-on-a-posix-system.pdf) | [Repo Home](../../../) | [Chapter 7 — Terminals and Devices →](05-terminals.html)
<!-- /web-nav-bot -->
