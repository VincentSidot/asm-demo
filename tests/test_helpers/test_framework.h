#ifndef TEST_FRAMEWORK_H
#define TEST_FRAMEWORK_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "asm_functions.h"

#define ARRAY_SIZE(arr) (sizeof(arr) / sizeof((arr)[0]))

// Test assertion macros
#define TEST_ASSERT(condition) \
    do { \
        if (!(condition)) { \
            printf("ASSERTION FAILED: %s at %s:%d\n", #condition, __FILE__, __LINE__); \
            exit(1); \
        } \
    } while (0)

#define TEST_ASSERT_EQUALS(expected, actual) \
    do { \
        if ((expected) != (actual)) { \
            printf("ASSERTION FAILED: Expected %ld, got %ld at %s:%d\n", \
                   (long)(expected), (long)(actual), __FILE__, __LINE__); \
            exit(1); \
        } \
    } while (0)

#define TEST_ASSERT_STREQ(expected, actual) \
    do { \
        if (strcmp((expected), (actual)) != 0) { \
            printf("ASSERTION FAILED: Strings not equal at %s:%d\n", __FILE__, __LINE__); \
            printf("  Expected: '%s'\n", (expected)); \
            printf("  Actual:   '%s'\n", (actual)); \
            exit(1); \
        } \
    } while (0)

#define TEST_ASSERT_STDOUT(expected_output, fn, arg) \
    do { \
        char* output = capture_stdout(fn, arg); \
        TEST_ASSERT(output != NULL); \
        TEST_ASSERT_STREQ(expected_output, output); \
        free(output); \
    } while (0)

// Test runner macros
#define TEST_RUN(test_name) \
    do { \
        printf("Running test: %s...\n", #test_name); \
        test_name(); \
        printf("PASSED: %s\n\n", #test_name); \
    } while (0)

// Test setup and teardown
typedef void (*TestFunction)();

void run_all_tests(TestFunction tests[], const char* test_names[], int count);

/**
 * @brief Run function and capture its stdout output
 * @param fn Function to run
 * @param arg Argument to pass to the function
 * @return Captured output as a string (must be freed by caller, NULL on error)
 */
char* capture_stdout(void (*fn) (void*), void* arg);

void assert_stdout(void (*fn) (void*), void* arg, const char* expected_output);

#endif // TEST_FRAMEWORK_H
