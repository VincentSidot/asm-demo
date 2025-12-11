#include "../test_helpers/test_framework.h"

// void perform_test_puts(void (*fn) (void), const char* expected_output) {
//     const char* output = capture_stdout((void (*) (void*)) fn, NULL);
//     TEST_ASSERT(output != NULL);
//     TEST_ASSERT_STREQ(expected_output, output);
//     return;
// }

#define TESTCASE(name, str) \
    void __inner_test_puts_##name(void* __unused) { (void)__unused; _puts(str); } \
    void test_puts_##name() { TEST_ASSERT_STDOUT(str, __inner_test_puts_##name, NULL); }

TESTCASE(simple_string, "Hello, World!")
TESTCASE(empty_string, "")
TESTCASE(long_string, "This is a very long string that should be printed without any issues. "
                     "It contains multiple sentences and should demonstrate that the puts function "
                     "can handle longer strings correctly.")
TESTCASE(with_newlines, "Line 1\nLine 2\nLine 3")
TESTCASE(special_chars, "Special chars: !@#$%^&*()_+-=[]{}|;:',.<>?/")


// Test runner for puts tests
void run_puts_tests() {
    TestFunction tests[] = {
        test_puts_simple_string,
        test_puts_empty_string,
        test_puts_long_string,
        test_puts_with_newlines,
        test_puts_special_chars
    };

    const char* test_names[] = {
        "test_puts_simple_string",
        "test_puts_empty_string",
        "test_puts_long_string",
        "test_puts_with_newlines",
        "test_puts_special_chars"
    };

    run_all_tests(tests, test_names, 5);
}
