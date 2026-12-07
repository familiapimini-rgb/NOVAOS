PREFIX ?= /usr

.PHONY: check install

check:
	sh bin/nova-center selftest

install:
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/nova-center
	install -m 755 bin/nova-center $(DESTDIR)$(PREFIX)/bin/nova-center
	install -m 644 catalog/x1502va.cat $(DESTDIR)$(PREFIX)/share/nova-center/x1502va.cat
