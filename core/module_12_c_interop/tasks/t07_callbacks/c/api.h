#ifndef CALLBACKS_API_H
#define CALLBACKS_API_H

#include <stddef.h>

typedef void (*int_visitor)(void *context, int value);
typedef int (*int_predicate)(void *context, int value);
typedef int (*int_compare)(const void *a, const void *b);

/* Calls visit(context, values[i]) for every element in order. */
void visit_ints(const int *values, size_t len, int_visitor visit, void *context);

/* Returns the number of elements for which predicate returns non-zero. */
size_t count_if(const int *values, size_t len, int_predicate predicate, void *context);

/* Sorts values in place with qsort and compare. */
void sort_ints(int *values, size_t len, int_compare compare);

#endif
