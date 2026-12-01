#include <stdlib.h>

#include "api.h"

void visit_ints(const int *values, size_t len, int_visitor visit, void *context) {
    for (size_t i = 0; i < len; i++) visit(context, values[i]);
}

size_t count_if(const int *values, size_t len, int_predicate predicate, void *context) {
    size_t count = 0;
    for (size_t i = 0; i < len; i++) {
        if (predicate(context, values[i]) != 0) count++;
    }
    return count;
}

void sort_ints(int *values, size_t len, int_compare compare) {
    if (len < 2) return;
    qsort(values, len, sizeof(int), compare);
}
