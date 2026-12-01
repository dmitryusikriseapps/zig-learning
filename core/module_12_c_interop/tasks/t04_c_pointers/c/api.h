#ifndef ARRAYS_API_H
#define ARRAYS_API_H

#include <stddef.h>

/* Returns the sum of values; values may be NULL when len is 0. */
long long sum_ints(const int *values, size_t len);

/* Returns a pointer to the first element equal to needle, or NULL. */
int *find_int(int *values, size_t len, int needle);

/* Returns a pointer to the largest element (the first one on ties), or NULL when len is 0. */
const int *max_element(const int *values, size_t len);

/* Sets out[i] to start + i * step. */
void fill_range(int *out, size_t len, int start, int step);

/* Swaps the values a and b point to. */
void swap_ints(int *a, int *b);

/* Returns a pointer to a static array of 4 ints holding 10, 20, 30, 40 and stores its length in len. */
const int *static_table(size_t *len);

#endif
