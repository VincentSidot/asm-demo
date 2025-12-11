#include <stdio.h>
#include <string.h>

#define INVALID_INDEX ((size_t) !0)


typedef struct {
    void (*run_tests)();
    const char* name;
} TestModule;

// Forward declarations of test runners
void run_strlen_tests();
void run_puts_tests();
void run_printf_tests();


static TestModule test_modules[] = {
    { run_strlen_tests, "strlen" },
    { run_puts_tests, "puts" },
    { run_printf_tests, "printf" },
};

static size_t num_modules = sizeof(test_modules) / sizeof(test_modules[0]);


size_t findModuleIndex(const char* name) {
    size_t result = INVALID_INDEX;
    for (size_t i = 0; i < num_modules; i++) {
        if (strcmp(test_modules[i].name, name) == 0) {
            result = i;
            break;
        }
    }
    return result;
}


int main(int argc, char* argv[]) {
    printf("=== Coroutines Assembly Tests ===\n\n");

    if (argc == 1) {
        // Run all tests
        for (size_t i = 0; i < num_modules; i++) {
            printf("=== %s Tests ===\n", test_modules[i].name);
            test_modules[i].run_tests();
            printf("\n");
        }
    } else {
        size_t index = findModuleIndex(argv[1]);
        if (index == INVALID_INDEX) {
            printf("Unknown test suite: %s\n", argv[1]);
            printf("Usage: %s [strlen|puts|printf]\n", argv[0]);
            return 1;
        } else {
            printf("=== %s Tests ===\n", test_modules[index].name);
            test_modules[index].run_tests();
        }
    }

    return 0;
}
