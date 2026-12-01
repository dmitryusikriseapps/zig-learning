#include "api.h"

long long sum_ints(const int *values, size_t len) {
    long long sum = 0;
    for (size_t i = 0; i < len; i++) sum += values[i];
    return sum;
}

int *find_int(int *values, size_t len, int needle) {
    for (size_t i = 0; i < len; i++) {
        if (values[i] == needle) return &values[i];
    }
    return NULL;
}

const int *max_element(const int *values, size_t len) {
    if (len == 0) return NULL;
    const int *max = &values[0];
    for (size_t i = 1; i < len; i++) {
        if (values[i] > *max) max = &values[i];
    }
    return max;
}

void fill_range(int *out, size_t len, int start, int step) {
    for (size_t i = 0; i < len; i++) out[i] = start + (int)i * step;
}

void swap_ints(int *a, int *b) {
    int tmp = *a;
    *a = *b;
    *b = tmp;
}

static const int table[4] = {10, 20, 30, 40};

const int *static_table(size_t *len) {
    *len = sizeof(table) / sizeof(table[0]);
    return table;
}
