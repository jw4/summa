# Summa Time Tracker Makefile
# ============================

# Program name
TARGET := summa

# Version from git
GIT_VERSION := $(shell git describe --abbrev=4 --dirty --always --tags 2>/dev/null || echo "unknown")

# Installation directories
PREFIX ?= $(HOME)
BINDIR := $(PREFIX)/bin
MANDIR := $(PREFIX)/share/man/man1

# Compiler settings
CC ?= cc
CFLAGS := -Wall -Wextra -std=c99
CPPFLAGS := -DVERSION=\"$(GIT_VERSION)\"
CPPFLAGS += -D_POSIX_C_SOURCE=200809L
LDFLAGS :=

# Build mode (debug or release)
BUILD_MODE ?= release

ifeq ($(BUILD_MODE),debug)
	CFLAGS += -g -O0 -DDEBUG
else
	CFLAGS += -O2
endif

# Source and object files
SRCS := summa.c summa_scan.c summa_db.c
OBJS := $(SRCS:.c=.o)

# SQLite3 linking
LDFLAGS += -lsqlite3

# Default target
.DEFAULT_GOAL := build

# ============= Main Targets =============

.PHONY: help
help:
	@echo "Summa Build System"
	@echo "=================="
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Main targets:"
	@echo "  build       Build the summa executable (default)"
	@echo "  test        Run the test suite"
	@echo "  install     Install to $(BINDIR)"
	@echo "  uninstall   Remove from $(BINDIR)"
	@echo "  clean       Remove build artifacts"
	@echo "  man         Preview the man page"
	@echo ""
	@echo "Build options:"
	@echo "  debug       Build with debugging symbols"
	@echo "  release     Build optimized version"
	@echo ""
	@echo "Variables:"
	@echo "  PREFIX=dir  Installation prefix (default: $(PREFIX))"
	@echo "  CC=compiler C compiler (default: $(CC))"

.PHONY: build
build: $(TARGET)

.PHONY: all
all: build

# ============= Build Rules =============

$(TARGET): $(OBJS)
	$(CC) $^ -o $@ $(LDFLAGS)
	@echo "Built $(TARGET) ($(BUILD_MODE) mode)"

%.o: %.c
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

# ============= Build Modes =============

.PHONY: debug
debug:
	$(MAKE) BUILD_MODE=debug clean build

.PHONY: release
release:
	$(MAKE) BUILD_MODE=release clean build

# ============= Testing =============

.PHONY: test
test: build
	@echo "Running test suite..."
	@./test_summa.sh

.PHONY: check
check: test

# ============= Installation =============

.PHONY: install
install: build install-man
	@echo "Installing $(TARGET) to $(BINDIR)..."
	@mkdir -p $(BINDIR)
	@cp $(TARGET) $(BINDIR)/
	@chmod 755 $(BINDIR)/$(TARGET)
	@echo "Installation complete"

.PHONY: install-man
install-man:
	@echo "Installing man page to $(MANDIR)..."
	@mkdir -p $(MANDIR)
	@cp summa.1 $(MANDIR)/
	@chmod 644 $(MANDIR)/summa.1
	@echo "Man page installed"

.PHONY: uninstall
uninstall:
	@echo "Removing $(TARGET) from $(BINDIR)..."
	@rm -f $(BINDIR)/$(TARGET)
	@echo "Removing man page from $(MANDIR)..."
	@rm -f $(MANDIR)/summa.1
	@echo "Uninstall complete"

# ============= Maintenance =============

.PHONY: clean
clean:
	@echo "Cleaning build artifacts..."
	@rm -f $(TARGET) $(OBJS)
	@echo "Clean complete"

.PHONY: distclean
distclean: clean
	@rm -f *~ *.bak

# ============= Development Helpers =============

.PHONY: run-example
run-example: build
	@echo "# 2024-01-15" | ./$(TARGET)
	@echo "0900-1000 Team meeting #meeting" | ./$(TARGET)
	@echo "1000-1200 Development #coding" | ./$(TARGET)

.PHONY: man
man:
	@man ./summa.1

.PHONY: valgrind
valgrind: debug
	valgrind --leak-check=full --show-leak-kinds=all ./$(TARGET) testdata/synthetic_3month.md

.PHONY: format
format:
	@echo "Note: No automatic formatting for C files"
	@echo "Please ensure code follows project style guidelines"

# ============= Dependencies =============

# Header dependencies for proper incremental builds
HEADERS := summa.h summa_scan.h summa_db.h

summa.o: summa.c $(HEADERS)
summa_scan.o: summa_scan.c summa.h summa_scan.h
summa_db.o: summa_db.c $(HEADERS)

# Print Makefile variables for debugging
.PHONY: print-%
print-%:
	@echo '$*=$($*)'
