# {{c:id20500}} — Startup: crt0

*The rule: nothing runs that you cannot see.*

**Startup code** is whatever runs between the kernel starting your program and your `main` beginning.

## {{s:id20501}} — The Shape of a Program

```c
/* Standard C */
int main(int argc, char **argv);
```
```c4
// C4
pub define main(args [][]u8, env [][]u8) Status {
    return 0;
}
```

C gives you `argv`, an array of pointers to strings that each end in a zero byte, and a separate count. C4 gives you a slice of slices: each argument carries its own length, and so does the list. They are slices of bytes (`u8`), not of text, because the kernel does not promise that an argument is valid **UTF-8** (today's way of encoding every written language in bytes, of which your ASCII is the first 128 characters). Turning bytes into text is a checked step that can fail.

`Status` is the program's verdict on itself, zero for success. The system keeps only eight bits of it, so C's `return 256;` reports success. In C4 `Status` is a `u8` and 256 does not compile. `exit` has the type `never`: the compiler knows that nothing follows it.

## {{s:id20502}} — Nothing Before, Nothing After

No C4 function runs before `main`. Global values are constants, filled in when the program is built. (Constructors inside C libraries you link still run, because those libraries depend on them.)

No C4 function runs after `main` either. There is no `atexit` list and no hidden flush. A buffered writer is a value your program holds, and the compiler refuses a program that can forget it ({{c:id20800}}). The lost output and the doubled output both disappear.

## {{s:id20503}} — What Startup Keeps

The table the kernel passes, called the **auxiliary vector**, is something C reads and throws away. C4 keeps it as typed values:

```c4
let page usize := runtime.auxv.page_size;
let seed [16]u8 := runtime.auxv.random;
```

It holds the size of a memory **page** (the unit in which the kernel hands out memory), which optional instructions the processor has, sixteen random bytes fresh for each run, and where to find the **vDSO**, a sliver of kernel code mapped into your program so that reading the clock need not enter the kernel.

## {{s:id20504}} — Only the Steps You Need

| Step | Done only when |
|---|---|
| Adjusting addresses at load | the program may be loaded anywhere |
| Private variables for threads | the program has some |
| Planting the canary | stack protection is switched on |
| Building `args` and `env` | `main` asks for them |
| Running C's constructors | a C library has some |

A `main` that takes nothing and returns a constant needs a handful of instructions before it and one request to the kernel after it. A PDP-11 programmer would call that normal.

## {{s:id20505}} — Whose _start

There can be only one `_start`. In a program made wholly of C4 it is C4's. In a program linked with C's runtime it is C's, and C4 steps aside: the compiler writes an ordinary C `main` that builds `args` and `env` and calls yours. {{c:id20700}} gives the rules.
