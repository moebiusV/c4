# {{d:id01700}}

## From C to C4

| C | C4 | Where |
|---|---|---|
| `int main(int, char **)` | `define main(args [][]u8, env [][]u8) Status` | {{c:id00500|num}} |
| `errno` | a `tunion` result and `match` | {{c:id00800|num}} |
| `printf` | typed `put` calls on a `Writer` | {{c:id00800|num}} |
| `atoi`, `strtol` | `scan_u64` and friends | {{c:id00900|num}} |
| `mkstemp`, `rename` | `create_temp`, `commit` | {{c:id01000|num}} |
| `time_t` and timeouts | TAI types and deadlines | {{c:id01100|num}} |
| `system` | `spawn` with a slice of arguments | {{c:id01100|num}} |
| `rand` | `random_fill`; `rng_seeded` for tests | {{c:id01200|num}} |
| `math.h`, `-lm` | nothing to include or link | {{c:id01300|num}} |
| implicit conversion | `as` with a named policy | {{c:id01400|num}} |
| `-ffreestanding` | `rt(none)` | {{c:id00700|num}} |

## Profiles

| Profile | You get |
|---|---|
| `rt(none)` | your own symbols and nothing else |
| `rt(c4rt)` | compiler helpers |
| `rt(c4)` | C4 startup, helpers and library |
| `rt(c)` | all of C4 beside all of C |

## Tools

| Command | Answers |
|---|---|
| `c4 explain fn NAME` | registers, layout, and every routine the function calls |
| `c4 explain link PROG` | why each routine is in the program |
| `c4 abi-diff OLD NEW` | what clients must edit or recompile |
| `--show-resolved` | the call behind each piece of sugar |
