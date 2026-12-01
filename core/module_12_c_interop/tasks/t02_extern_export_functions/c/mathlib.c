#include <stdarg.h>
#include <stddef.h>
#include <stdint.h>

/* Implemented in Zig. */
int zig_scale(int value);

int clamp_int(int value, int lo, int hi) {
    if (value < lo) return lo;
    if (value > hi) return hi;
    return value;
}

double average(const double *values, size_t count) {
    if (count == 0) return 0.0;
    double sum = 0.0;
    for (size_t i = 0; i < count; i++) sum += values[i];
    return sum / (double)count;
}

uint32_t checksum(const uint8_t *bytes, size_t len) {
    uint32_t hash = 2166136261u;
    for (size_t i = 0; i < len; i++) {
        hash ^= bytes[i];
        hash *= 16777619u;
    }
    return hash;
}

int sum_ints(int count, ...) {
    va_list args;
    va_start(args, count);
    int sum = 0;
    for (int i = 0; i < count; i++) sum += va_arg(args, int);
    va_end(args);
    return sum;
}

long long sum_scaled(const int *values, size_t len) {
    long long sum = 0;
    for (size_t i = 0; i < len; i++) sum += zig_scale(values[i]);
    return sum;
}
