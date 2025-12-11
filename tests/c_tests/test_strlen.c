#include <string.h>

#include "../test_helpers/test_framework.h"

void test_strlen(const char* str) {
    size_t len = strlen(str);
    unsigned long result = _strlen(str);
    TEST_ASSERT_EQUALS(len, result);
}

void test_strlen_empty_string() {
    const char* empty = "";
    test_strlen(empty);
}

void test_strlen_single_char() {
    const char* single = "a";
    test_strlen(single);
}

void test_strlen_normal_string() {
    const char* normal = "hello world";
    test_strlen(normal);
}

void test_strlen_long_string() {
    const char* long_str = "This is a longer string to test the strlen function";
    test_strlen(long_str);
}

void test_strlen_with_spaces() {
    const char* spaces = "  hello  world  ";
    test_strlen(spaces);
}

// Test runner for strlen tests
void run_strlen_tests() {
    TestFunction tests[] = {
        test_strlen_empty_string,
        test_strlen_single_char,
        test_strlen_normal_string,
        test_strlen_long_string,
        test_strlen_with_spaces
    };

    const char* test_names[] = {
        "test_strlen_empty_string",
        "test_strlen_single_char",
        "test_strlen_normal_string",
        "test_strlen_long_string",
        "test_strlen_with_spaces"
    };

    run_all_tests(tests, test_names, 5);
}
