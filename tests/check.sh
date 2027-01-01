#!/bin/sh
set -eu

here=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
out="$here/tests/out"
mkdir -p "$out"

HBNF=${HBNF:-hbnf}
CC=${CC:-cc}

TMPL_FLAG=""
if [ -n "${HBNF_TEMPLATES:-}" ]; then
    TMPL_FLAG="--templates=$HBNF_TEMPLATES"
elif [ -d "$here/../status-check/hbnf/templates" ]; then
    TMPL_FLAG="--templates=$here/../status-check/hbnf/templates"
elif [ -d "$here/../hbnf/templates" ]; then
    TMPL_FLAG="--templates=$here/../hbnf/templates"
elif [ -d "$HOME/.local/share/hbnf/templates" ]; then
    TMPL_FLAG="--templates=$HOME/.local/share/hbnf/templates"
fi

echo "1. Generating C, Rust, Zig, and Ada parsers from grammars/c4-core.hbnf..."
"$HBNF" "$here/grammars/c4-core.hbnf" $TMPL_FLAG --backend=c > "$out/c4core.c"
"$HBNF" "$here/grammars/c4-core.hbnf" $TMPL_FLAG --backend=rust > "$out/c4core.rs"
"$HBNF" "$here/grammars/c4-core.hbnf" $TMPL_FLAG --backend=zig > "$out/c4core.zig"
"$HBNF" "$here/grammars/c4-core.hbnf" $TMPL_FLAG --backend=ada > "$out/c4core.ada"

echo "2. Building C smoke driver..."
cat > "$out/driver.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include "c4core.c"

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "usage: %s file.c4\n", argv[0]);
        return 2;
    }
    FILE *fp = fopen(argv[1], "rb");
    if (!fp) { perror(argv[1]); return 2; }
    fseek(fp, 0, SEEK_END);
    long sz = ftell(fp);
    fseek(fp, 0, SEEK_SET);
    char *buf = malloc((size_t)sz + 1);
    if (!buf) return 2;
    size_t n = fread(buf, 1, (size_t)sz, fp);
    fclose(fp);
    buf[n] = '\0';

    struct translation_unit_list tree = {0};
    char err[512] = {0};
    size_t line = 0, col = 0;
    if (!parse_text(buf, &tree, err, sizeof(err), &line, &col)) {
        fprintf(stderr, "PARSE FAIL (%s:%zu:%zu): %s\n", argv[1], line, col, err);
        free(buf);
        return 1;
    }
    free_translation_unit(&tree);
    printf("OK: %s (%zu bytes)\n", argv[1], n);
    free(buf);
    return 0;
}
EOF

"$CC" -std=gnu11 -Wall -Wextra -Wno-unused-function -Wno-type-limits -Wno-missing-field-initializers -I"$out" "$out/driver.c" -o "$out/driver"

if command -v rustc >/dev/null 2>&1; then
    echo "2b. Compiling generated Rust parser with rustc..."
    rustc --crate-type=lib -A warnings "$out/c4core.rs" -o "$out/libc4core.rlib"
fi

echo "3. Running positive test cases..."
for f in "$here"/tests/*.c4; do
    "$out/driver" "$f"
done

echo "4. Checking rejected C syntax (must fail to parse)..."
for bad in \
    'fn f() { let x := a == b; }' \
    'fn f() { let x := a != b; }' \
    'fn f() { let x := a && b; }' \
    'fn f() { let x := a || b; }' \
    'fn f() { let x := a ? b : c; }' \
    'fn f() { let x := 1; x =- 4; }' \
    'struct Bad { a [_]u8; }' \
    'define f(a [_]u8) {}' \
    'define f() [_]u8 { return 0; }' \
    'type Bad is [_]u8;' \
    'define f() usize { sizeof([_]u8) }' \
    'define f() { let p *[_]u8 := null; }' \
    'define f() { let a [_][_]u8 := ([_]u8){ 1 }; }' \
    'define f(x u8) u8 { x as [_]u8 }' \
    'pub opaque struct bad;'
do
    printf '%s\n' "$bad" > "$out/bad.c4"
    if "$out/driver" "$out/bad.c4" >/dev/null 2>&1; then
        echo "FAIL: should have rejected: $bad" >&2
        exit 1
    fi
done
echo "OK: all forbidden C constructs rejected"

echo "5. Checking characters that may not be in a name (must fail to parse)..."
# no-break space, zero-width space, right-to-left override, not sign, box
for c in '\302\240' '\342\200\213' '\342\200\256' '\302\254' '\342\226\241'
do
    printf "define f() u32 { let a${c}b u32 := 1; 0 }\n" > "$out/bad.c4"
    if "$out/driver" "$out/bad.c4" >/dev/null 2>&1; then
        echo "FAIL: should have rejected a name holding bytes $c" >&2
        exit 1
    fi
done
# the same line with an allowed character must parse
printf 'define f() u32 { let a\303\251b u32 := 1; 0 }\n' > "$out/good.c4"
"$out/driver" "$out/good.c4" >/dev/null
echo "OK: names accept UTF-8 and refuse spaces, controls and notation"
