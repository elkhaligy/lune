ID      = io.github.elkhaligy.Lune
PREFIX ?= /usr/local
BIN     = $(PREFIX)/bin
LIB     = $(PREFIX)/lib/lune
SHARE   = $(PREFIX)/share
ICONS   = $(SHARE)/icons/hicolor
# A folder of icons with a cache is only searched through it, so a new icon is
# not found until the cache is rebuilt. Packages have their own step for this.
ICON_CACHE = if [ -z "$(DESTDIR)" ] && [ -f "$(ICONS)/icon-theme.cache" ]; then gtk-update-icon-cache -q -t -f "$(ICONS)"; fi
BUNDLE  = build/linux/x64/release/bundle

.PHONY: run test build install uninstall

run:
	flutter run -d linux --release

test:
	scripts/check-agent-docs.sh
	flutter analyze
	flutter test

build:
	# DESTDIR is for install: CMake would read it and put the bundle there.
	# The whole icon font: an incremental build can keep a stale subset of it,
	# and icons added since then show as nothing.
	env -u DESTDIR -u MAKEFLAGS flutter build linux --release --no-tree-shake-icons

install: build
	install -d "$(DESTDIR)$(LIB)" "$(DESTDIR)$(BIN)" "$(DESTDIR)$(SHARE)/applications"
	cp -r $(BUNDLE)/. "$(DESTDIR)$(LIB)/"
	ln -sfn "$(LIB)/lune" "$(DESTDIR)$(BIN)/lune"
	sed -e 's|@bindir@|$(BIN)|' data/$(ID).desktop.in > "$(DESTDIR)$(SHARE)/applications/$(ID).desktop"
	chmod 644 "$(DESTDIR)$(SHARE)/applications/$(ID).desktop"
	install -Dm644 data/$(ID).svg "$(DESTDIR)$(SHARE)/icons/hicolor/scalable/apps/$(ID).svg"
	install -Dm644 data/$(ID).metainfo.xml "$(DESTDIR)$(SHARE)/metainfo/$(ID).metainfo.xml"
	$(ICON_CACHE)

# Removes only what install created.
uninstall:
	rm -rf "$(DESTDIR)$(LIB)"
	rm -f "$(DESTDIR)$(BIN)/lune"
	rm -f "$(DESTDIR)$(SHARE)/applications/$(ID).desktop"
	rm -f "$(DESTDIR)$(SHARE)/icons/hicolor/scalable/apps/$(ID).svg"
	rm -f "$(DESTDIR)$(SHARE)/metainfo/$(ID).metainfo.xml"
	$(ICON_CACHE)
