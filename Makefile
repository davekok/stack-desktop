PREFIX     ?= /usr/local
SYSCONFDIR ?= /etc
# where login screens look for sessions
SESSIONDIR ?= /usr/share/wayland-sessions
VERSION     = 0.1.1

all: stack-session.sh stack.desktop

stack-session.sh: stack-session Makefile
	sed -e 's|@SYSCONFDIR@|$(SYSCONFDIR)|' stack-session > $@

stack.desktop: stack.desktop.in Makefile
	sed -e 's|@BINDIR@|$(PREFIX)/bin|' stack.desktop.in > $@

install: all
	install -Dm755 stack-session.sh $(DESTDIR)$(PREFIX)/bin/stack-session
	install -Dm755 stack-screenshot $(DESTDIR)$(PREFIX)/bin/stack-screenshot
	install -Dm644 stack.desktop $(DESTDIR)$(SESSIONDIR)/stack.desktop
	for f in rc.xml autostart environment; do \
	    install -Dm644 labwc/$$f $(DESTDIR)$(SYSCONFDIR)/xdg/stack/labwc/$$f; \
	done
	for f in themes/Stack/openbox-3/*; do \
	    install -Dm644 $$f $(DESTDIR)$(PREFIX)/share/$$f; \
	done

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/stack-session $(DESTDIR)$(PREFIX)/bin/stack-screenshot \
	      $(DESTDIR)$(SESSIONDIR)/stack.desktop
	rm -rf $(DESTDIR)$(SYSCONFDIR)/xdg/stack $(DESTDIR)$(PREFIX)/share/themes/Stack

clean:
	rm -f stack-session.sh stack.desktop

.PHONY: all install uninstall clean
