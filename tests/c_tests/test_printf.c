#include "../test_helpers/test_framework.h"


#define TESTCASE(name, expected, ...)                                                               \
    void __inner_test_printf_##name(void* __unused) { (void)__unused;  _printf(__VA_ARGS__); }      \
    void test_printf_##name() {                                                                     \
        TEST_ASSERT_STDOUT(expected, __inner_test_printf_##name, NULL);                             \
    }                                                                                               \

TESTCASE(simple_string, "Hello, World!\n", "Hello, World!\n")
TESTCASE(char_format, "Character: A\nMultiple chars: X Y Z\n", "Character: %c\nMultiple chars: %c %c %c\n", 'A', 'X', 'Y', 'Z')
TESTCASE(string_format, "String: Hello\nMultiple strings: Hello World !\n", "String: %s\nMultiple strings: %s %s %s\n", "Hello", "Hello", "World", "!")
TESTCASE(decimal_format, "Decimal: 42\nMultiple decimals: 1 2 3\n", "Decimal: %d\nMultiple decimals: %d %d %d\n", 42, 1, 2, 3)
TESTCASE(based_format, "Hex: 2a | 2A\nOctal: 52\nBinary: 101010\n", "Hex: %x | %X\nOctal: %o\nBinary: %b\n", 42, 42, 42, 42)
TESTCASE(mixed_format, "Mixed: Value 123 A\nComplex: 1 test B 42\n", "Mixed: %s %d %c\nComplex: %d %s %c %d\n", "Value", 123, 'A', 1, "test", 'B', 42)
TESTCASE(literal_percent, "100% complete\n", "100%% complete\n")
TESTCASE(long_string,
         "This is a very long formatted string with 42 numbers and some text. "
         "It should handle X formatting correctly even with long strings.\n",
         "This is a very long formatted string with %d numbers and %s text. "
         "It should handle %c formatting correctly even with long strings.\n",
         42, "some", 'X')

// Test runner for printf tests
void run_printf_tests() {

    TestFunction tests[] = {
        test_printf_simple_string,
        test_printf_char_format,
        test_printf_string_format,
        test_printf_decimal_format,
        test_printf_based_format,
        test_printf_mixed_format,
        test_printf_literal_percent,
        test_printf_long_string
    };

    const char* test_names[] = {
        "test_printf_simple_string",
        "test_printf_char_format",
        "test_printf_string_format",
        "test_printf_decimal_format",
        "test_printf_based_format",
        "test_printf_mixed_format",
        "test_printf_literal_percent",
        "test_printf_long_string"
    };

    TEST_ASSERT_EQUALS(ARRAY_SIZE(tests), ARRAY_SIZE(test_names));

    run_all_tests(tests, test_names, ARRAY_SIZE(tests));
}
