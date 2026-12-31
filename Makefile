# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT

CARGO ?= cargo
INSTALL ?= install
PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
MANDIR ?= $(PREFIX)/share/man/man1
DESTDIR ?=

.PHONY: all check clippy test fmt man man-check install uninstall clean

all: fmt check clippy test

check:
	$(CARGO) check --all-targets --all-features

clippy:
	$(CARGO) clippy --all-targets --all-features -- -D warnings

test:
	$(CARGO) test --all-features

fmt:
	$(CARGO) fmt --all -- --check

# The page is written by hand, as the server reads its own arguments; the
# test compares it with `agtmls-lsp --help`.
man:
	$(CARGO) test --locked --test man

# Installs into an empty folder and checks the page there with man.
man-check:
	rm -rf target/stage
	$(MAKE) DESTDIR=target/stage PREFIX=/usr install
	./scripts/check-man.sh target/stage/usr

install:
	$(CARGO) build --release --locked
	$(INSTALL) -d "$(DESTDIR)$(BINDIR)" "$(DESTDIR)$(MANDIR)"
	$(INSTALL) -m 755 target/release/agtmls-lsp "$(DESTDIR)$(BINDIR)/agtmls-lsp"
	$(INSTALL) -m 644 man/agtmls-lsp.1 "$(DESTDIR)$(MANDIR)/agtmls-lsp.1"

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/agtmls-lsp" "$(DESTDIR)$(MANDIR)/agtmls-lsp.1"

clean:
	$(CARGO) clean
