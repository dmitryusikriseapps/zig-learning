#include <string.h>

#include "checksum.h"

#ifndef CHECKSUM_SEED
#error "CHECKSUM_SEED must be defined"
#endif

unsigned int checksum(const char *text) {
    unsigned int hash = CHECKSUM_SEED;
    size_t len = strlen(text);
    for (size_t i = 0; i < len; i++) {
        hash = hash * 31u + (unsigned char)text[i];
    }
    return hash;
}
