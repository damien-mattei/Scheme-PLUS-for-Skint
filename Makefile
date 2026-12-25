# Makefile of Scheme+ for Skint (Skint 0.8.5)
# author: Damien Mattei

# make           : expands every library of Scheme+ in lib/ (tools/make-libraries.scm) , and compiles the result : Skint has only
#                  syntax-rules , the converted programs and the libraries are plain Skint code , without the macros of Scheme+
#                  make SKINT=/path/bin/skint the first time when skint is not in the PATH (the path is kept in .skint)
# make test      : the tests (tests/annotation.sh , tests/errors.sh , tests/run-tests.sh , and tests/sweet-testsuite.sh : the
#                  test suite of the sweet-expressions)
# make examples  : converts the examples (examples/Makefile)
# The generated files are in lib/ , in the directories output_files_directory/ and in .skint

SHELL := /bin/bash

SKINT := $(or $(SKINT),$(shell cat .skint 2>/dev/null),skint)

SOURCES := $(wildcard expander/*.scm tools/make-libraries.scm Scheme+.sld Scheme+/*.sld SRFI-105/*.sld SRFI-110/*.sld *-infix2prefix4skint.scm)

all: .skint lib/sweet-infix2prefix4skint.code

.skint:
	@command -v "$(SKINT)" > /dev/null || { echo "Skint is not found : make SKINT=/path/of/skint"; exit 1; }
	@echo "$$(command -v "$(SKINT)")" > .skint

# lib/sweet-infix2prefix4skint.code is written the last one
lib/sweet-infix2prefix4skint.code: $(SOURCES)
	@mkdir -p lib
	"$(SKINT)" tools/make-libraries.scm < /dev/null
	@test $@ -nt tools/make-libraries.scm

test: all
	tests/annotation.sh
	tests/errors.sh
	tests/run-tests.sh
	tests/sweet-testsuite.sh

examples: all
	$(MAKE) -C examples

.PHONY: all test examples
