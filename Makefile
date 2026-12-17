PREFIX ?= /usr/local
DESTDIR ?=

all:

install:
	install -Dm755 gacc $(DESTDIR)$(PREFIX)/bin/gacc

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/gacc

check:
	bash -n gacc
	@if command -v shellcheck >/dev/null; then shellcheck gacc; fi

.PHONY: all install uninstall check
