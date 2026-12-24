<!-- web-nav-top -->
[← Chapter 4 — The Crown Jewel: The Operator Precedence Ladder](04-precedence.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 6 — Tunion, Match, and Disciplined Early-C Overlays →](06-tunion-overlays.html)

---
<!-- /web-nav-top -->

# Chapter 5 — Syntax Niceties That Pay Rent

*Footguns solved: Spiral-rule declarations (Footgun #2), `++`/`--` sequencing (Footgun #3), implicit declarations (Footgun #5), and `=`/`==`/comma traps (Footgun #11).*

C4 does not invent new punctuation for novelty. Every syntactic departure from standard C earns its rent by closing an ambiguity, eliminating an ancient bug class, or making everyday systems code readable on the first pass.

## §5.1 — Splitting Definition, Equality, and Assignment

C overloaded `=` for assignment and invented `==` for equality, then spent fifty years emitting compiler warnings for `if (x = 5)`. C4 splits three distinct concepts into three distinct tokens:

```c
// Standard C: = assigns and == compares; no distinct is keyword
#define LIMIT 1024
typedef uint16_t Port;
const uint32_t x = 10;
uint32_t y = 0;
y = x + 1;
if (x == 10) { ... }
if ((line = read_line()) != NULL) { ... }
```
```c4
// C4: strict three-way split between is, :=, and =
const LIMIT is 1024;             // compile-time definition
type  Port  is u16 be nowrap;    // compile-time type definition

let x u32 := 10;                 // runtime immutable binding
var y u32 := 0;                  // runtime mutable binding
y := x + 1;                      // mutation (Unicode alias: ←)

if (x = 10) { ... }              // equality check (always bool)
if ((line := read_line()) <> null) // explicit assign-and-test
```

There is no `==` in C4. `=` is never permitted as an assignment or initializer.

## §5.2 — Inequality, Inclusive Ranges, and Membership

Once compound assignment claims `/=` for divide-assign, `!` is prefix dereference, and `~` is bitwise NOT, the clean ASCII spelling for not-equal is Pascal, Modula-2, and SQL's **`<>`** (paired with Unicode **`≠`**, U+2260). The lexer rejects `!=` outright so C muscle memory never silently misparses.

Humans read `0..255` as covering every value of a `u8`. C4 therefore makes **`..` inclusive** by default and reserves **`...`** for the rarer half-open exclusive range (`0...len`). Membership tests use the keyword **`in`** at the comparison tier:

```c
// Standard C: != for not-equal; manual bounds & index loops
if (x != 0) { ... }
if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')) { ... }
for (size_t i = 0; i < buf_len; i++) { ... }
```
```c4
// C4: <> / ≠ not-equal; .. inclusive & ... half-open; in range
if (x <> 0) { ... }
type BytePct is u8 where self in 0..100;
if (c in 'a'..'z' or c in 'A'..'Z') { ... }
for i in 0...buf.len { ... }

// Sugar -> Desugaring for `in` range membership (subject ONCE):
//   next_byte() in 'a'..'z'   (inclusive ..)
{
    let _c u8 := next_byte();
    ('a' <= _c) and (_c <= 'z');
}
//   idx in 0...buf.len        (half-open ...)
{
    let _i usize := idx;
    (0 <= _i) and (_i < buf.len);
}
```

## §5.3 — References Without Sigil Soup: Address-Of and Prefix Dereference

A *pointer* or *reference* simply holds the memory address where a value lives; *address-of* gets that memory location, and *dereferencing* follows the address to read or write the value stored there. Because `*` means multiplication and `&` means bitwise AND, C4 frees both characters from pointer duty:
- **`@x`** takes the address of `x` (BCPL's spelling, and Pascal's and Delphi's).
- **`@T`** is the reference type (`define swap(a @T, b @T) where T is pod`, where `pod` means Plain Old Data: raw copyable bytes with no hidden destructors).
- **References auto-deref** on ordinary use, keeping pointer-heavy code free of sigil clutter.
- **Prefix `!r`** explicitly dereferences `r` when you need to name the pointee directly: C's prefix `*r`, not Swift's postfix force-unwrap `x!`.

**Both sigils come home.** C descends from BCPL by way of B. In BCPL, `@E` is the address of a location and `!E` is the contents of the word that `E` points to, an operator first spelled `rv` and later `!`. B replaced it with the unary `*`, and C inherited that. C4's `@x` and `!r` return to the spelling of C's own grandparent. (Sources: Dennis Ritchie, *The Development of the C Language*; Martin Richards, *The BCPL Cintsys and Cintpos User Guide*, "Prefixed Expression Operators".)

FORTH uses the same two characters differently:

| Sigil | FORTH | BCPL and C4 |
|---|---|---|
| `@` | fetch: from an address to its value | address-of: from a variable to its address |
| `!` | store a value at an address | dereference: the thing at an address, read or written |

For `@` the inversion is complete. For `!` it is only half: `!p := 42` stores, as FORTH's `!` does, but `x := !p` fetches, which is FORTH's `@`. In C4, as in BCPL, the side of `:=` decides; in FORTH the word does. ML, in both its Standard ML and OCaml forms, sides with BCPL on loading: `!r` returns the value held in the reference cell `r`, and `r := v` stores `v` there, with no sigil.

The two characters turn up around memory in other places too:

| Where | Sigil | What it does there |
|---|---|---|
| PDP-11 assembly, on the machine where C grew up | `@` | "deferred" addressing: go through the address to reach the operand, as in `@(R1)+` |
| BBC BASIC | `!` | read or write the four-byte word at an address |
| Pascal (Turbo Pascal, Delphi, Free Pascal) | `@` | address-of |
| MUMPS | `@` | indirection: use a variable's contents as the name |
| Clojure | `@` | read the value held by a reference |
| Haskell arrays | `!` | read the element at an index |
| Scheme and Clojure | `!` | a name ending in it (`set!`, `swap!`) changes something, which is a store |

```c
// Standard C: & overlaps bitwise AND; * overlaps multiply
int x = 10;
int *p = &x;
*p = 42;
int y = *p + 1;
```
```c4
// C4: @ addr-of, @T ref (auto-deref), !r explicit deref
var x i32 := 10;
let p @i32 := @x;
!p := 42;                     // explicit prefix dereference
let y i32 := p + 1;           // references auto-deref on read
```

Built-in compiler intrinsics moved off `@` into the `intrinsic.` namespace (`intrinsic.typeinfo`, `intrinsic.src`, `intrinsic.config`, `intrinsic.build`, `intrinsic.source`) so `@` belongs cleanly to references.

## §5.4 — Progn Blocks, No Comma Operator, and No Ternary

Every braced block `{ ... }` is an expression with **Lisp `progn` semantics**: it evaluates each statement in sequence and yields the value of its final expression, whether or not a trailing semicolon is present:

```c
// Standard C: comma sequences inside parens; ?: for condition
uint32_t tmp;
uint32_t computed = (tmp = acc * 2, tmp + 1);
uint8_t  grade    = (score >= 90) ? 'A' : 'B';
```
```c4
// Sugar (progn block and expression if ... then ... else):
let computed u32 := {
    let tmp u32 := acc * 2;
    tmp + 1;
};
let grade u8 := if score >= 90 then 'A' else 'B';

// Desugars to (PCC / GNU C statement-expression lowering):
uint32_t computed = ({
    uint32_t tmp = acc * 2;
    tmp + 1;
});
uint8_t grade = ({
    uint8_t _res;
    if (score >= 90) { _res = 'A'; } else { _res = 'B'; }
    _res;
});
```

C4 explicitly rejects Rust's trailing-semicolon trap, where adding `;` silently discards the block's result. GNU statement expressions `({ a; b; c })` cease to be a special extension because they fall straight out of parenthesizing an ordinary block expression.

Two C footguns vanish as a direct consequence:
1. **No comma sequence operator:** `{ a; b; c }` already sequences expressions cleanly, so `,` is purely a separator (call arguments, mini-fold arguments, `where` clauses).
2. **No `?:` ternary operator:** `if cond then a else b` (and expression-valued block `if`) handles conditionals cleanly, leaving **`?` reserved** for future `tunion` error propagation (`f()?`).

## §5.5 — Juxtaposed Initializers and Compound-Literal Constructors

Historic Research Unix V4, V5, and V6 C wrote initializers without `=` (`int rflg 1;`). At bare `let`/`var`/`const` declarations (and function parameter defaults), C4 permits K&R juxtaposed initializers alongside `:=`:

```c
// Standard C: = initializer; no default parameter values
const uint32_t x = 5;
int count = 0;
void connect(uint16_t port, uint8_t retries); // pass all args
```
```c4
// Sugar (pre-V5 K&R juxtaposed initializers & param defaults):
let x u32 5;
var count 0;
define connect(port u16 be 80, retries u8 3) { ... }

// Desugars to (canonical := bindings and defaults):
let x u32 := 5;
var count := 0;
define connect(port u16 be := 80, retries u8 := 3) { ... }
```

Pattern-matching bindings (`if match Ok(fd) := open(path)`) always require `:=`.

For aggregate construction, Rust and Go suffer from a notorious header-brace ambiguity (`if match Some(x) := Packet { v: 1 } { ... }` collides with the `if` body's `{`). C4 eliminates that ambiguity structurally by adopting **C99's compound-literal shape `(Type){ ... }`** for construction while keeping `Type { ... }` for patterns:

```c
// Standard C99: compound literal uses = inside fields
struct PacketHeader hdr = (struct PacketHeader){
    .version = 4, .flags = 0, .length = 64
};
```
```c4
// C4: same (Type){ ... } shape avoids header brace clash
let hdr PacketHeader := (PacketHeader){
    .version: 4,
    .flags:   0,
    .length:  64
};
```

## §5.6 — Go-Style Functions and the Death of the Spiral Rule

C's "declaration mirrors use" principle is the sole cause of the spiral rule (`int (*(*fp)(int))[10]`). C4 drops that principle outright:
- Functions use `define` (or `fn`), grouped same-type parameters, no `->`, and native multiple return values:
  ```c
  // Standard C: out-pointer needed for second return value
  int divmod(int a, int b, int *rem) {
      *rem = a % b;
      return a / b;
  }
  ```
  ```c4
  // C4: grouped same-type params + native multiple returns
  pub define divmod(a, b i32) (i32, i32) {
      return (a / b, a % b);
  }
  ```
- **A bare function name is its address** (a one-word copyable value; no `@` needed because a function has no by-value form, matching the "names are addresses" rule of inline assembly in Chapter 13).
- **`()` is the sole call applicator** (`fp(x)`, never `(*fp)(x)`).
- **A function type is `define(params) ret`** (the definition minus name and body).

Compare declaring a callback pointer that takes an `i32` and returns a pointer to an array of 10 `i32`s, plus writing a generic `swap`:

```c
// Standard C: spiral rule + (*fp) + typeless void * swap
int (*(*handler)(int))[10];
int (*arr)[10] = (*handler)(42);

void swap_raw(void *a, void *b, size_t sz) {
    char tmp[sz];
    memcpy(tmp, a, sz); memcpy(a, b, sz); memcpy(b, tmp, sz);
}
```
```c4
// C4: left-to-right type; bare name is address; () is sole call
let handler define(i32) *[10]i32 := get_handler();
let arr *[10]i32 := handler(42);

// Call-site reference visibility (@ pts at, auto-deref reads):
define swap(a, b @T) where T is pod {
    let t T := a;
    a := b;
    b := t;
}
swap(@x, @y);   // call site visibly shows by-reference passing

// Desugars to (explicit prefix ! dereference of each pointee):
define swap(a, b @T) where T is pod {
    let t T := !a;
    !a := !b;
    !b := t;
}
```

Because function types are written as types rather than mirrors of calls, the spiral rule never forms. Indirect calls gain type-precise forward-edge CFI (Control-Flow Integrity, ensuring an indirect call can only jump to a valid function with a matching signature) automatically, and forging a function pointer from an integer requires an explicit, auditable view event.

## §5.7 — Small Letters and Capitals in Type Names

A type name in small letters says the type is fundamental: `bool`, `u8` and `stmt` in the language, `buf`, `file` and `inode` in a system built with it. A type that stands further from the foundation often reads better with a capital, as `Port`, `Mutex` and `UartRegs` do. A name ending in `_t`, as C writes `size_t` and `pid_t`, is a derived type and never a fundamental one. This is a convention, and the compiler accepts either.

C4 is a UTF-8 language, in its names as in its symbols. A name may use any character beyond ASCII except spaces, invisible controls and the symbols C4 itself writes with, such as `≤` and `←`. Most writing systems have no capital letters: Latin, Greek, Cyrillic and Armenian do; Hebrew, Arabic, Devanagari, Chinese and Japanese do not. In C4 a letter without case counts as a capital, so a type may be named in any of them without claiming to be fundamental. Go asks about the first letter too and answers the other way: a letter without case is not a capital. In Go the capital is what exports a name, so a name that begins with a Japanese character cannot be exported without a letter put in front of it. In C4 `pub` does the exporting and the capital carries no such weight.

## §5.8 — Per-File Editions and First-Class Semantic Versions

Because C4's edition path evolves tokens cleanly under the **two-edition rule** (free a token as a hard error in edition k+1 before reassigning it in k+2), any source file may open with a per-file edition directive before its first statement (comments allowed above it):

```c
// Standard C: version checks via #if macros and structs
#if __STDC_VERSION__ < 201112L
#error "C11 or newer required"
#endif
struct semver { int maj, min, patch; const char *pre; };
int semver_lt(struct semver a, struct semver b); // manual cmp
```
```c4
// C4: per-file edition directive + first-class versions
c4ver v1.0.0

let ok  bool := v1 = v1.0.0;        // zero-padded release eq
let pre bool := v1.2-rc9 < v1.2-rc10; // numeric digit-run cmp
```

That directive rests on a **first-class `v`-prefix semantic version type** usable directly in expressions (`v1`, `v1.2`, `v1.2.3`, with undotted pre-release suffixes like `v1.2-rc1` or `v1.2-mat3`). Versions support `<`, `<=`, `>`, `>=`, `=`, `<>` under a **PEP 440 plus natural digit-run hybrid** ordering (`dev < a/alpha < b/beta < rc/c/pre < custom tag < release < post`, zero-padded release segments so `v1 = v1.0.0`, and numeric digit-run comparison so `v1.2-rc9 < v1.2-rc10` and `v1.2-mat3 < v1.2-mat4`).

**Where these forms come from.** Those not credited above:

| C4 form | Elsewhere | What C4 does with it |
|---|---|---|
| `:=` to assign, `=` to compare | ALGOL 60 and Pascal | `==` does not exist |
| `..` and `...` | Pascal's `..` includes both ends; Ruby has both spellings with the same meanings | ranges and `in` share them |
| `in` | Pascal's set membership | tests ranges at the comparison level |
| Expression `if ... then ... else` | ALGOL 60 | replaces `?:` |
| `?` kept for error propagation | Rust's `?` | reserved for `tunion` |
| `define` | newLISP and Scheme use the word too | the form is Go's: grouped parameters, several results |
| Left-to-right types | Pascal and Go read this way too | no "declaration mirrors use" |
| Per-file edition | Perl's `use v5.36` and Racket's `#lang` are per file too; Rust has editions | a bare version, `c4ver v1.0.0` |

<!-- web-nav-bot -->
---

[← Chapter 4 — The Crown Jewel: The Operator Precedence Ladder](04-precedence.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 6 — Tunion, Match, and Disciplined Early-C Overlays →](06-tunion-overlays.html)
<!-- /web-nav-bot -->
