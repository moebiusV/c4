<!-- web-nav-top -->
[← Chapter 11 — The Representation Floor: Cooperative Inline Assembly](11-inline-asm.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 13 — The Grammar Is the Standard →](10b-grammar.html)

---
<!-- /web-nav-top -->

# Chapter 12 — Special Forms: The Piece of Lisp That C Never Had

*A special form decides for itself whether, when and how often its arguments are evaluated. In C4 you can write one.*

## §12.1 — Early C's Bare-Bones Lisp

A function receives values: every argument is evaluated before the function starts. `if` cannot work that way, or both branches would run. Neither can `while`, which evaluates its condition again on every turn. A form with rules of its own for its arguments is a **special form**, the Lisp name for it. Lisp let programmers write new ones. C kept that right for the compiler writer, and special forms were one of the things sorely missed from Lisp.

Early C did a good deal of what Lisp did, in a very bare and uncontrolled way. It passed functions around by address, but they carried no variables with them. It had `setjmp` and `longjmp` for throwing and catching, with nothing to check that the place thrown to still existed. For new special forms it had `cpp`, which pastes text. Steve Bourne wrote the Version 7 shell in an Algol of his own making:

```c
/* from the V7 shell's mac.h */
#define IF      if(
#define THEN    ){
#define FI      ;}
#define LOOP    for(;;){
#define POOL    }
```

And it had a tail call of a sort. In the oldest C on the PDP-11 a function's result came back in register `r0`, and a bare `return;` did not touch `r0`. A function that called another and then returned bare therefore handed its caller the other function's result, by leaving the return register alone:

```c
/* Early C: no value named, yet the caller gets g's */
f(x)
{
    g(x + 1);
    return;
}
```

It worked until somebody added a statement between the call and the return. C4 keeps what was wanted and makes it say so: `return tail g(x + 1)` is a tail call that the compiler guarantees or refuses (cf. §9.3, page 61), and a special form is declared as one.

C4's own special forms include the loops, `match`, `asm { }`, `regex { }`, `fmt { }`, `sql { }` and `hbnf { }`, and yours stand beside them.

## §12.2 — The Loops Are Special Forms

`while`, `for`, `loop`, `foreach` and `for ... fold` are not compiler magic. They are special forms, **operatives** that receive their arguments unevaluated, and their bodies are `asm`:

```c4
operative while(cond operand bool, body operand stmt) {
    asm (llvm) {
    .continue:
        br i1 eval(cond), label .body, label .break;
    .body:
        eval(body);
        br label .continue;
    .break:
    }
}
```

`operand bool` says that `cond` arrives as an expression, not as an answer, and `eval(cond)` says where it is evaluated: here, at the top of every turn. A `break` in the body jumps to `.break`, and a `continue` to `.continue`.

The block is tagged `llvm` because the intermediate representation (IR) of a compiler is an assembly language too, for a machine with as many registers as you like. PCC's, GCC's and LLVM's are all legitimate varieties of `asm`, written `asm (pcc)`, `asm (gcc)` and `asm (llvm)` (cf. §11.2, page 70). A loop written in one of them runs on every processor that back end reaches.

So a control structure C never had is a few lines of your own. This one tests at the bottom and stops when the test comes true:

```c4
operative repeat(body operand stmt, cond operand bool) {
    asm (x86_64) {
    .top:
        eval(body);
    .continue:
        test eval(cond), 1;
        jz .top;
    .break:
    }
    else {
        for (var again := true; again; again := not eval(cond)) {
            eval(body);
        }
    }
}
```

Nothing is called and nothing is allocated. The form expands where you use it, and the optimizer sees ordinary jumps.

## §12.3 — New Control Structures Without call/cc

Scheme can build any control structure you like from `call-with-current-continuation`, which hands the program "the rest of the computation" as a value to keep and call later, as often as it pleases. It is powerful and it is a horror: the stack may have to be copied or entered twice, a function may return a second time, and neither the reader nor the compiler can see where control will go.

C4 does not need it. A new control structure is a set of labels and jumps in an `asm` block, all of them visible in one place. Generators come from `yield`, compiled to a state machine (cf. §9.3, page 61).

This is no quarrel with **continuation passing**, where the caller says what happens next by handing over a function to be called with the result. That is an honest way to write a program: the continuation is an argument you can see, and it is called where the code says. With a guaranteed tail call it costs no stack:

```c4
define find(xs []i64, key i64, found define(usize), missing define()) {
    for (var i usize := 0; i < xs.len; i += 1) {
        if (xs[i] = key) { return tail found(i); }
    }
    return tail missing();
}
```

The quarrel is only with capturing the continuation behind the program's back.

## §12.4 — Text or Tree: Each Form Has a Grammar

A special form takes its operands in one of two ways. It is handed the **AST** (abstract syntax tree: the program as the compiler parsed it), as `while` and `repeat` are, or it parses the **text** of its block itself, as `regex { }` and `sql { }` do. Either way, what it accepts is written down as an HBNF (HyperBNF) grammar, the same notation in which C4 itself is defined (cf. Chapter 13, page 85).

The block that holds a grammar is a special form too, `hbnf { }`, or in full `hyperbnf { }`. The rule named for an operative gives the form its surface syntax, and the names in the rule are its parameters:

```c4
hbnf {
    repeat = "repeat" body "until" "(" cond ")" ";"
}
```

Now the form reads as though it had always been in the language:

```c4
repeat {
    n := read(fd, @buf);
} until (n <= 0);
```

A little language inside C4 is therefore declared in C4: its grammar says what may be written, and its operative says what that means. A mistake in the block is a compile error with a line number.

## §12.5 — Little Languages in Blocks

Patterns and formatted text are small languages, so each has a block of its own that the compiler reads and checks, as `asm { }` does for instructions.

A `regex { }` block follows Perl's layout rules: white space is layout and `#` starts a comment. Write a literal space as a backslash and a space, or `[ ]`, and a literal `#` as `\#`. A bad pattern is a compile error, named groups become typed fields of the match, and matching takes linear time, so there are no backreferences.

```c4
let date := regex {
    (?<year>  \d{4} )  -
    (?<month> \d\d  )  -
    (?<day>   \d\d  )      # day of the month
};
```

A `fmt { }` block is text with holes. `\{n}` puts a value in, `\{n:04x}` adds `printf`'s codes, checked against the type, and `\{n=}` writes the name with the value, `n=42`. Everything else is text: quotes and balanced braces need no escaping, so JSON and templates pass through untouched. A lone brace is `\x7B` or `\}`.

```c4
out.put(fmt {{"n": \{n:04x}}});  // {"n": 002a} for 42
var line [..64]byte utf8 := fmt {port \{port=}};
```

The result always goes somewhere you named, a stream, a buffer or a declared `String`, so nothing is allocated behind your back.

SQL goes in `sql { }`. A C4 name inside it is passed to the database as a bound parameter and is never pasted into the statement, so injection cannot be written. Pasting a table or column name takes its own explicit form.

> **Aside: these are special forms.** `regex { }`, `fmt { }`, `sql { }` and `asm { }` are not four exceptions built into the compiler for favoured languages. C4 has special forms, as Lisp does: each of these is one, with an HBNF grammar for what goes between the braces, and you can write your own. Even the loops are special forms, written over assembly (cf. Chapter 12, page 78).

## §12.6 — The Forms the Macros Needed

When we audited the entire Research Unix V7 kernel and userland (plus `pari.h`), roughly 96% of all `#define` macros collapsed cleanly into `const`, `is`, guaranteed-DCE `if`, and mandatory `inline`. The remaining ~3.8% fell into six small, well-understood special-form capabilities:
1. Struct field / member aliases (`b_actf` aliasing `av_forw`).
2. Place-yielding lvalue forms (`gel(x, i) := v`).
3. Conditionally evaluated (call-by-name) arguments, with evaluation mode visible in the signature (for `ASSERT` and `sputc`).
4. Source-text capture via `intrinsic.source(e)` (replacing Reiser `cpp` stringification in assertions).
5. Hygienic-by-default binding with explicit capture declarations when referencing caller locals.
6. Named pattern groups inside `match` (replacing awk's `LEAF`/`UNARY` case-label macros).

## §12.7 — Hybrid Linkable Fexprs

An operative is what Lisp calls a **fexpr**: a procedure that is given its operands unevaluated.

For general **operatives / fexprs** (June 2026, drawing on LISP 1.5, John Shutt's Kernel/`$vau`, Nathan Braswell's Kraken online partial evaluator, and Ross Angle's Fexpress binding-time contracts), C4 avoids the false choice between banning dynamic operatives and turning the whole language into a slow interpreter.

Parameter modes form one clean three-point axis: **evaluated `value`**, **`@T` reference**, and **unevaluated `operand T`**. Resolvable operatives compile via partial evaluation and binding-time contracts straight down to native machine instructions. Unresolvable dynamic operatives fall into a residual bucket handled by **`eval(term, env_record) -> value`**, where **`eval` is an ordinary library function linked in only when used** (zero bytes in binaries that never need it). Escaping operands carry an explicit first-class `env_record` with known layout (containing only referenced free variables), solving the classic upward-funarg problem (returning an unevaluated expression or closure that still references local variables after the enclosing function's stack frame has exited) with zero dynamic stack peeking:

```c
// Standard C: cpp stringification + unhygienic macro expansion
#define ASSERT_EQ(cond) do { \
    if (!(cond)) panic("failed: " #cond " at " __FILE__); \
} while (0)
#define UNLESS(c, body) do { if (!(c)) { body; } } while (0)
```
```c4
// Special form: conditional argument + source-text capture
operative assert_eq(cond operand bool) {
    if (not eval(cond)) {
        panic("failed: ", intrinsic.source(cond),
              " at ", intrinsic.src());
    }
}

// Compile-time resolvable operative (0 `eval` linked!):
operative unless(cond bool, body operand stmt) {
    if (not cond) { eval(body); }
}

// Sugar (call sites):
unless (cache.ready) { rebuild_cache(@cache); }
assert_eq(hdr.version = 4);

// Desugars to (partially evaluated at compile time):
if (not cache.ready) { rebuild_cache(@cache); }
if (not (hdr.version = 4)) {
    panic("failed: ", "hdr.version = 4", " at ", "net.c4:42");
}

// Dynamic operative: links `eval` only when invoked at runtime
let thunk := capture(env_record { limit, scale }, body_term);
let res   := eval(thunk.term, thunk.env);
```

## §12.8 — Seeing What a Form Became

A programmer who builds control structures out of assembly will want to read what came out. `decompile` returns the code generated for a function. Its second argument says in what shape:

```c4
let tree := decompile(myfunc, ast);      // the asm, as a tree
let text := decompile(myfunc, string);   // the asm, as text
let ir   := decompile(myfunc, string, as: llvm);
```

The `ast` form is the same tree an `asm { }` block parses to, so a program can walk it, count its instructions, compare two of them or splice one into another `asm` block. The `string` form is for reading and printing. Without `as:` you get the assembly of the target being built; with it, the IR of PCC, GCC or LLVM.

Both are answered while compiling, so they cost nothing in a program that does not ask, and a test can hold a new form to its promise:

```c4
// spin_form uses repeat; spin_hand is written with loop and break
compt_if (decompile(spin_form, ast) <> decompile(spin_hand, ast)) {
    compt_error("repeat costs more than the loop by hand");
}
```

**Where these forms come from.**

| C4 form | Elsewhere | What C4 does with it |
|---|---|---|
| Special forms of your own | Lisp's fexprs and macros | operands and their evaluation are declared |
| Loops defined in the language | Lisp's `do` and `loop`; Forth's compiling words | written over `asm` or IR |
| Hygienic binding | Scheme's macros | capture is declared |
| `eval` and operatives | LISP 1.5, Kernel's `$vau`, Kraken and Fexpress | linked in only when used |
| `decompile` | Common Lisp's `disassemble`; Forth's `see` | returns a tree or text, while compiling |
| `regex { }` | braced strings in newLISP; layout from Perl's `/x` | a block the compiler reads |
| Named groups, checked patterns | Perl, .NET and Swift | groups are typed fields |
| No backreferences, linear time | awk, RE2 and Go | the same |
| `fmt { }` | Python's f-strings, C's `printf` codes | holes are `\{ }`, so bare braces stay text |
| `\{x=}` | Python 3.8 | the same |
| `sql { }` | COBOL's `EXEC SQL`; Python 3.14 t-strings | names are bound, never pasted |

Every special form in this chapter rests on one shared engine: the HyperBNF grammar that defines C4 itself, explored in Chapter 13.

<!-- web-nav-bot -->
---

[← Chapter 11 — The Representation Floor: Cooperative Inline Assembly](11-inline-asm.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 13 — The Grammar Is the Standard →](10b-grammar.html)
<!-- /web-nav-bot -->
