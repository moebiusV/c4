<!-- web-nav-top -->
[← Chapter 12 — Special Forms: The Piece of Lisp That C Never Had](10a-special-forms.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 14 — Modules, Concurrency, and Whole-Program Debuggability →](12-modules-concurrency-debug.html)

---
<!-- /web-nav-top -->

# Chapter 13 — The Grammar Is the Standard

*C4 is defined by its HyperBNF grammar. The file that says what the language is, is the file the parser is made from.*

## §13.1 — One File, No Second Opinion

Most languages are defined by a document in English, and each compiler is somebody's reading of it. Where two readers differ, there are two languages. C has shown how this goes: Chapter 4 tells of two Unix compilers, both shipped on one system, that parsed the same expression differently.

C4 does not leave the question open. Its grammar is the specification. The grammar is written in HyperBNF, `hbnf` turns it into a parser, and a program is a C4 program when that parser accepts it. Prose explains what the constructs mean; on what may be written, the grammar has the last word, and it cannot drift away from the implementation because the implementation is generated from it. What a program does when it runs on a real machine under a real system has to be specified as well; that is the business of Volume 2.

Here is the operator ladder of Chapter 4, as the grammar has it:

```text
exp-expr         = unary-expr [ "^" exp-expr ]
shift-expr       = exp-expr *( ( "<<" / ">>" ) exp-expr )
mul-expr         = shift-expr *( ( "*" / "/" / "%" ) shift-expr )
add-expr         = mul-expr *( ( "+" / "-" ) mul-expr )
band-expr        = add-expr *( "&" !"=" add-expr )
bxor-expr        = band-expr *( ( "#" !"=" / u-xor ) band-expr )
bor-expr         = bxor-expr *( "|" !"=" bxor-expr )
range-expr       = bor-expr [ ( "..." / ".." ) bor-expr ]
cmp-expr         = range-expr *( cmp-op range-expr )
cmp-op           = one of ( "<=" ">=" "<>" "<" ">" "in" )
                 / eq-op / u-le / u-ge / u-ne
land-expr        = cmp-expr *( "and" cmp-expr )
lxor-expr        = land-expr *( "xor" land-expr )
lor-expr         = lxor-expr *( "or" lxor-expr )
```

Fifteen tiers of precedence can be argued about in prose for a long time. These lines can only be read one way. A formatter, a linter, an editor or a translator built from the same file agrees with the compiler about every program, without having copied anything. `hbnf` writes the parser in C, Rust, Zig or Ada. And an edition of the language is a grammar: the `c4ver` line at the top of a file chooses which one reads it.

## §13.2 — The Rise and Fall of yacc

The idea is old. John Backus wrote ALGOL's syntax as formulas in 1959, so that two implementors could not quietly ship two languages, and Peter Naur tidied the notation into what we call BNF. In the early 1970s Stephen Johnson, at Bell Labs, wanted to add an operator to the B compiler and found its handwritten parser painful to change. Al Aho pointed him at Donald Knuth's work on LR parsing, and the result was **yacc**, "yet another compiler-compiler". You wrote BNF with a little C attached to each rule, and out came a parser. For twenty years that was how compilers were begun.

Then the big compilers walked away from it. GCC replaced its C++ grammar with a handwritten parser in 2004 and did the same for C in 2006, and Clang never used a generator. The reasons were practical:

- yacc builds a table-driven machine that looks one token ahead. When a grammar does not fit, it reports a *shift/reduce conflict* between states you never wrote, not a mistake in a rule you did.
- The words are split off into a second tool, `lex`, with its own notation.
- Real languages depend on context. In C, `a * b;` declares a pointer if `a` names a type and multiplies otherwise. The cure was the *lexer hack*: the parser's actions filled a symbol table and the lexer read it to decide what kind of token a name was, a back channel the grammar never mentioned.
- Context had nowhere to go but the C actions, so part of what the language accepted was written only there, out of sight of the rules and of any other tool.

So the grammar in the back of the language manual and the parser inside the compiler went their separate ways, and the grammar stopped being a standard of anything.

## §13.3 — Context, Under Control

Few real grammars are **context-free** (each rule meaning the same thing wherever it is used). Names change what follows them, columns matter, one language sits inside another. A grammar notation that cannot say so does not remove the context; it pushes it into handwritten code.

HyperBNF lets the grammar say it, with a small set of tools, each with a limit on what it can do. Its parsers read top down, as a handwritten parser would; alternatives are tried in the order written, so there are no conflict tables; repetition is written as repetition; and the words and the sentences are in one notation.

**Named sets, with scopes.** This is C's `typedef` problem, solved in the grammar where anybody can read it:

```text
context types
context vars

typedef-declaration = "typedef" declaration-specifiers declarator("types") *( "," declarator("types") ) ";"
known-type          = identifier in types
typedef-name        = known-type not in vars
compound-statement  = "{" %scope *block-item "}"
```

A declaration adds a name to a set, a rule asks the set, and `%scope` takes the names away again at the closing brace. A wrong guess by the parser puts the sets back.

**Text that must come again.** `"<" name as t ">" *node "</" $t ">"` says that a closing tag repeats the opening one.

**Rules with parameters.** One rule stands for a family:

```text
binary(N in 1..17) := binary(N+1) *( op(N) binary(N+1) )
binary(17)         := unary
```

**Where on the line.** `where (col = 6)` holds only in that column.

**A change of language.** A rule may hand a stretch of text to another grammar and take it back afterwards. This is what happens at `asm { }`, `regex { }` and `hbnf { }` (cf. Chapter 12, page 78). C4 itself was shaped to need little else: a constructor is written `(T){ ... }` so that the parser need not know whether `T` is a type to know where a body begins.

## §13.4 — The Hard Cases

The test of a notation is the languages that were given up on.

**ALGOL 68** was defined with van Wijngaarden's two-level grammar, in which rules make rules, so that the grammar itself could say that both sides of an assignment agree. It was exact, it was notoriously hard to read, and in its full strength no parser generator could run it; compiler writers rewrote the syntax by hand. HyperBNF takes the useful half. A rule with parameters over a finite set is a hyper-rule that expands into ordinary rules before the parser is built, and the names declared so far are a context. Checking that types agree is left to a pass over the tree, where it belongs.

**C++** is the standing example of a language a generator cannot parse: `T(x);` may be a declaration or a call, and `a<b>c;` a template or two comparisons. The language was designed to be read with a symbol table, so the grammar is given one: sets of names kept in a tree of scopes, asked as `x in types within A`. A lookup settles what more lookahead never could. On a test set of 28 such statements, with namespaces, base classes and templates around them, a grammar of 64 lines reads 27 as the C++ standard demands.

**COBOL** has columns that mean something, hundreds of reserved words and text that is copied in and rewritten before it is read. Column tests, sets of words and rewrite rules in the grammar cover them. The COBOL grammar is about 440 lines, and it reads all 459 programs of the NIST COBOL-85 validation suite in free format (those that use `COPY` or `REPLACE` are counted apart, and have a grammar of their own that rewrites the text first).

The pay-off is size, and size is what lets a person hold a grammar in mind. The ALGOL 60 Report's BNF has 108 rules; the HyperBNF grammar has 47. GCC 4.0.4's yacc grammar for C has 172 rules; HyperBNF reads the same language in 80. Grammars that short can be read from top to bottom, argued over and amended. That is what a standard is for.

## §13.5 — Every C Since 1979

The oldest test is at home. HyperBNF has a grammar for each dialect of C that had a yacc grammar or a standard to be measured against, each checked with the code or compiler of its own time:

| Grammar | The C it reads | Checked against |
|---|---|---|
| `c79` | UNIX/32V: no prototypes, `=+`, an initializer without its `=` | the 32V source tree: all 901 files that preprocess with its headers |
| `c89` | ISO C90 | `gcc -std=c89 -pedantic-errors` |
| `c99` | ISO C99 | 1,549 of the 1,580 files gcc accepts; the rest are GNU spellings and one string that is not UTF-8 |
| `pcc99` | what PCC's yacc grammar reads | gcc and PCC's own grammar |
| `gnu99` | what GCC 4.0.4's yacc grammar reads | 1,883 of 1,953 files; the rest use features newer than GCC 4.0.4, or are not UTF-8 |
| `c11` | ISO C11, with the GNU forms system headers use | 2,478 of 2,481 files from Lua, zlib, mbedtls, SQLite, gcc's torture tests and others |

Read in order they are a history of the language. A reader can open `c79` beside `c89` and see what the committee added, rule by rule, in about a hundred lines each.

The preprocessor has a grammar too, and each C grammar includes one to match its own version of the language. It replaces a macro by its body, drops a false `#if` branch and reads an `#include` in place. Preprocessor and parser play a game of tag, each handing control to the other, and operate as one grammar: one program, with no text written out between two, much as the first C compilers kept the preprocessor inside `cc` itself. Rewrite rules do the replacing, and native code is interleaved with them where that makes the whole shorter, which is how HyperBNF is meant to be used.

Compilers bring things of their own to a source file before its first line: predefined macros, and answers to questions such as `__has_builtin`. GCC, LLVM, PCC and TinyCC are compared on various platforms to separate the common core from this hidden inheritance, which is kept in tables and documented apart. C4 has no preprocessor, but it must still read the C that has one, and these grammars are how C source is read to be turned into C4.

## §13.6 — Per-File Editions and First-Class Semantic Versions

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

**Where these ideas come from.**

| Idea | Source | What HyperBNF does with it |
|---|---|---|
| A grammar as the definition | Backus and Naur, ALGOL 60 | the parser is generated from it |
| Generating a parser | Irons; Schorre's META II; Johnson's yacc | top down, with no conflict tables |
| The notation | ABNF, the RFCs' grammar | extended to words, bytes and trees |
| Rules with parameters | van Wijngaarden, ALGOL 68 | parameters range over finite sets |
| Per-file edition | Perl's `use v5.36` and Racket's `#lang` are per file too; Rust has editions | a bare version, `c4ver v1.0.0`, selects the grammar |

With the single-file language complete and specified by its grammar, Chapter 14 scales out to modules, multi-core concurrency, and whole-program debuggability.

<!-- web-nav-bot -->
---

[← Chapter 12 — Special Forms: The Piece of Lisp That C Never Had](10a-special-forms.html) | [Contents](./) | [PDF](../the-c4-programming-language.pdf) | [Repo Home](../../) | [Chapter 14 — Modules, Concurrency, and Whole-Program Debuggability →](12-modules-concurrency-debug.html)
<!-- /web-nav-bot -->
