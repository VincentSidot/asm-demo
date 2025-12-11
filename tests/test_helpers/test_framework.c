#include "test_framework.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>



#define INITIAL_BUFFER_SIZE 256

/**
 * @brief Run function and capture its stdout output
 * @param fn Function to run
 * @return Captured output as a string (must be freed by caller, NULL on error)
 */
char* capture_stdout(void (*fn) (void*), void* arg) {
    pid_t cpid;
    int pipe_fds[2];
    size_t buffer_size;
    size_t total_read;
    ssize_t bytes_read;
    char* output;

    output = malloc(INITIAL_BUFFER_SIZE);
    if (!output) return NULL;

    buffer_size = INITIAL_BUFFER_SIZE;
    total_read = 0;

    // Create a pipe to capture stdout
    if (pipe(pipe_fds) == -1) {
        perror("pipe");
        goto errdefer_alloc;
    };

    cpid = fork();
    if (cpid == -1) {
        perror("fork");
        goto errdefer_pipe;
    }

    if (cpid == 0) {
        // Child process
        // Redirect stdout to the write end of the pipe
        close(pipe_fds[0]); // Close unused read end
        dup2(pipe_fds[1], STDOUT_FILENO);
        fn(arg);
        fflush(stdout); // Ensure all output is flushed
        close(pipe_fds[1]); // Close original write end
        _exit(0);
    }

    // Parent process
    close(pipe_fds[1]); // Close unused write end

    bytes_read = read(pipe_fds[0], output + total_read, buffer_size - total_read - 1);
    while (bytes_read > 0) {
        total_read += bytes_read;
        if (total_read >= buffer_size - 1) {
            buffer_size *= 2;
            char* new_output = realloc(output, buffer_size);
            if (!new_output) {
                perror("realloc");
                goto errdefer_pipe;
            }
            output = new_output;
        }
        bytes_read = read(pipe_fds[0], output + total_read, buffer_size - total_read - 1);
    }

    if (bytes_read == -1) {
        perror("read");
        goto errdefer_pipe;
    }

    close(pipe_fds[0]);
    waitpid(cpid, NULL, 0); // Wait for child process to finish
    output[total_read] = '\0'; // Null-terminate the string

    return output;

    errdefer_pipe:
        close(pipe_fds[0]);
        close(pipe_fds[1]);
    errdefer_alloc:
        free(output);
        return NULL;
}

void run_all_tests(TestFunction tests[], const char* test_names[], int count) {
    printf("Running %d tests...\n\n", count);

    for (int i = 0; i < count; i++) {
        printf("Test %d/%d: %s\n", i + 1, count, test_names[i]);
        tests[i]();
        printf("✓ PASSED: %s\n\n", test_names[i]);
    }

    printf("All tests passed!\n");
}
