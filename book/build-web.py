#!/usr/bin/env python3
"""Post-process buildabook's resolved Markdown chapters in book/web/ for GitHub Pages.

Adds Prev / Contents / PDF / Next navigation bars to every chapter page and builds
book/web/README.md so GitHub Pages renders each chapter as its own linked HTML page.
"""
import os
import re
import shutil
import sys

BOOK_DIR = os.path.dirname(os.path.abspath(__file__))
WEB_DIR = os.path.join(BOOK_DIR, "web")
FILEMAP = os.path.join(BOOK_DIR, "filemap.txt")


def read_order(chapters_dir):
    here = set(os.listdir(chapters_dir))
    entries = []
    seen = set()
    second = set()      # the entries the outline puts in Volume 2
    volume = 0
    with open(os.path.join(BOOK_DIR, "outline.txt")) as f:
        for line in f:
            if line.startswith("v:"):
                volume += 1
            m = re.match(r"[a-z]\d?:(id\d+)", line)
            if m and volume == 2:
                second.add(m[1])
    with open(FILEMAP) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            uid, fname = line.split(":", 1)
            fname = fname.strip()
            volume2 = uid.strip() in second
            if fname in here and fname not in seen and volume2 == chapters_dir.endswith("-system"):
                seen.add(fname)
                entries.append((uid.strip(), fname))
    return entries


def read_title(md_path):
    with open(md_path) as f:
        for line in f:
            if line.startswith("# "):
                return line[2:].strip()
    return os.path.basename(md_path)


def read_tagline(chapters_dir, fname):
    desc_path = os.path.join(chapters_dir, fname + ".desc")
    if not os.path.exists(desc_path):
        return ""
    with open(desc_path) as f:
        for line in f:
            if line.startswith("Tagline:"):
                return line.split(":", 1)[1].strip()
    return ""


VOLUMES = [
    ("the-c4-programming-language", "chapters", "", "The C4 Programming Language",
     "*Explosively powerful. Give me back my portable assembler.*"),
    ("using-c4-on-a-posix-system", "chapters-system", "system", "Using C4 on a POSIX System",
     "*Where C gets in your way, C4 makes a way.*"),
]


def build(slug, src, sub, book, motto):
    chapters_dir = os.path.join(BOOK_DIR, src)
    made = os.path.join(WEB_DIR, slug)
    out = os.path.join(WEB_DIR, sub)
    os.makedirs(out, exist_ok=True)
    up = "../../" if sub else "../"
    pages = []
    for uid, fname in read_order(chapters_dir):
        md_path = os.path.join(made, fname)
        if not os.path.exists(md_path):
            print(f"ERROR: missing resolved chapter {md_path}", file=sys.stderr)
            sys.exit(1)
        stem = fname[:-3]
        pages.append((md_path, fname, stem + ".html", read_title(md_path), read_tagline(chapters_dir, fname)))

    for i, (md_path, fname, html_name, title, tagline) in enumerate(pages):
        body = open(md_path).read().rstrip() + "\n"
        parts = []
        if i > 0:
            parts.append(f"[← {pages[i-1][3]}]({pages[i-1][2]})")
        parts.append("[Contents](./)")
        parts.append(f"[PDF]({up}{slug}.pdf)")
        parts.append(f"[Repo Home]({up}../)")
        if i + 1 < len(pages):
            parts.append(f"[{pages[i+1][3]} →]({pages[i+1][2]})")
        nav = " | ".join(parts)
        with open(os.path.join(out, fname), "w") as f:
            f.write(f"<!-- web-nav-top -->\n{nav}\n\n---\n<!-- /web-nav-top -->\n\n" + body
                    + f"\n<!-- web-nav-bot -->\n---\n\n{nav}\n<!-- /web-nav-bot -->\n")

    toc = [f"# {book}", "", motto, "",
           f"Read online chapter by chapter below, or download the typeset [**PDF**]({up}{slug}.pdf) "
           f"or single-file [**HTML**]({up}{slug}.html). Back to [C4 Home]({up}../).", "", "## Chapters", ""]
    for md_path, fname, html_name, title, tagline in pages:
        toc.append(f"- [**{title}**]({html_name}): {tagline}" if tagline else f"- [**{title}**]({html_name})")
    toc.append("")
    with open(os.path.join(out, "README.md"), "w") as f:
        f.write("\n".join(toc))
    shutil.rmtree(made)
    print(f"Built {len(pages)} linked chapter files in {out}/")


def main():
    for volume in VOLUMES:
        build(*volume)


if __name__ == "__main__":
    main()
