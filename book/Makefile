# book/Makefile — The C4 books, two volumes
BUILDABOOK ?= buildabook

all: pdf html web readme cover full

pdf:
	$(BUILDABOOK) typst --literal-code
	$(BUILDABOOK) pdf --literal-code

html:
	$(BUILDABOOK) html --literal-code

web:
	$(BUILDABOOK) markdown --literal-code --md-out web
	python3 build-web.py

cover: pdf
	$(BUILDABOOK) cover

full: pdf
	$(BUILDABOOK) full --literal-code

readme:
	$(BUILDABOOK) readme --literal-code
	python3 -c 'for p in ("README.md", "README-system.md"): s=open(p).read().replace(" \u2014 ", ": "); open(p,"w").write(s)'

check:
	$(BUILDABOOK) check --literal-code

clean:
	rm -rf rendered web *number_map.csv the-c4-programming-*.pdf the-c4-programming-*.html learning-c4-*.pdf learning-c4-*.html using-c4-*.pdf using-c4-*.html

.PHONY: all pdf html web readme cover full check clean
