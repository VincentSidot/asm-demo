#ifndef ASM_FUNCTIONS_H
#define ASM_FUNCTIONS_H

// Function declarations for assembly functions
// These match the assembly implementations in src/sys.s and src/lib.s

#ifdef __cplusplus
extern "C" {
#endif

// String length function
// @param str: null-terminated string
// @return: length of string (excluding null terminator)
unsigned long _strlen(const char* str);

// Print string to stdout
// @param str: null-terminated string to print
// @returns: number of characters written (like standard puts)
int _puts(const char* str);

// Print formatted string to stdout
// @param format: format string with specifiers
// @param ...: variable arguments matching format specifiers
// @returns: number of characters written (like standard printf)
int _printf(const char* format, ...);

// Exit program
// @param code: exit code
void _exit(int code);

#ifdef __cplusplus
}
#endif

#endif // ASM_FUNCTIONS_H
