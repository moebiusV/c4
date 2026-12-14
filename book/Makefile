# book/Makefile — The C4 Programming Language
BUILDABOOK ?= buildabook

all: pdf html web readme cover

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

readme:
	$(BUILDABOOK) readme --literal-code
	python3 -c 'p="README.md"; s=open(p).read().replace(" \u2014 ", ": "); open(p,"w").write(s)'

check:
	$(BUILDABOOK) check --literal-code

clean:
	rm -rf rendered web number_map.csv the-c4-programming-language.pdf the-c4-programming-language.html the-c4-programming-language-cover.pdf

.PHONY: all pdf html web readme cover check clean
