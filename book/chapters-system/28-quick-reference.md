# [[d:id21700]]

## From C to C4

| C | C4 | Where |
|---|---|---|
| `#include`, header guards | `module`, `import`, `use` | Volume 1 |
| `volatile`, hope | `atomic`, `shared`, `mmio` on the type | Volume 1 |
| `int main(int, char **)` | `define main(args [][]u8, env [][]u8) Status` | [[c:id20500|num]] |
| `errno` | a `tunion` result and `match` | [[c:id20800|num]] |
| `printf` | `printf`, its codes checked against the arguments | [[c:id20800|num]], [[c:id20900|num]] |
| `atoi`, `strtol` | `scan_u64` and friends | [[c:id20900|num]] |
| `mkstemp`, `rename` | `create_temp`, `commit` | [[c:id21000|num]] |
| `time_t` and timeouts | TAI types and deadlines | [[c:id21100|num]] |
| `system` | `spawn` with a list of arguments | [[c:id22500|num]] |
| `rand` | `random_fill`; `rng_seeded` for tests | [[c:id21200|num]] |
| `math.h`, `-lm` | nothing to include or link | [[c:id21300|num]] |
| silent conversion | `as` with a named policy | [[c:id21400|num]] |
| `-ffreestanding` | `rt(none)` | [[c:id20700|num]] |

## Profiles

| Profile | You get |
|---|---|
| `rt(none)` | your own symbols and nothing else |
| `rt(c4rt)` | the compiler's helpers |
| `rt(c4)` | C4's startup, helpers and library |
| `rt(c)` | all of C4 beside all of C |

## Tools

| Command | Answers |
|---|---|
| `c4 explain fn NAME` | registers, layout, and every routine the function calls |
| `c4 explain link PROG` | why each routine is in the program |
| `c4 abi-diff OLD NEW` | what clients must edit or recompile |
| `c4 translate` | turn C of any age into C4 |
| `c4 build` | build the program |
| `c4 fmt` | the one layout, and lint |
| `c4 fix` | mechanical changes to old code |
| `c4 graph writers NAME` | every place a shared variable is changed |
| `c4 graph effects NAME` | what a function can allocate, touch or ask of the kernel |
| `--show-resolved` | the call behind each piece of sugar |
