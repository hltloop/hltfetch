PREFIX ?= /usr
DESTDIR ?=

install:
	mkdir -p $(DESTDIR)$(PREFIX)/share/hltfetch/logos/
	install -m 644 logos/* $(DESTDIR)$(PREFIX)/share/hltfetch/logos/
	install -D -m 755 hltfetch.sh $(DESTDIR)$(PREFIX)/bin/hltfetch
