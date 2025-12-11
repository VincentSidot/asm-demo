# Test Makefile for coroutines project

# Directories
SRC_DIR := ../src
BUILD_DIR := ../build
TEST_BUILD_DIR := $(BUILD_DIR)/tests

# Compiler and tools
CC := gcc
FASM := fasm
AR := ar

# Compiler flags
CFLAGS := -Wall -Wextra -g -I.
LDFLAGS := -L$(TEST_BUILD_DIR)

# C test source files
TEST_SRC := \
    test_helpers/test_framework.c \
    c_tests/test_strlen.c \
    c_tests/test_puts.c \
    c_tests/test_printf.c \
    main_test_runner.c

# Object files
ASM_OBJ := $(BUILD_DIR)/lib.o
TEST_OBJS := $(TEST_SRC:%.c=$(TEST_BUILD_DIR)/%.o)

# Final executable
TEST_EXE := $(TEST_BUILD_DIR)/test_runner

.PHONY: all clean run dbg

all: $(TEST_EXE)

# Build C test objects
$(TEST_BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

# Link everything together
$(TEST_EXE): $(TEST_OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -no-pie $^ $(ASM_OBJ) -o $@

# Clean build artifacts
clean:
	rm -rf $(TEST_BUILD_DIR)

# Run tests
run: $(TEST_EXE)
	$(TEST_EXE)


# Debug build
dbg:
	$(MAKE) CFLAGS="$(CFLAGS) -DDEBUG" all
