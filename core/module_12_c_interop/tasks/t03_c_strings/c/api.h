#ifndef STRINGS_API_H
#define STRINGS_API_H

#include <stddef.h>

/* Counts the ASCII vowels a, e, i, o and u in either case. */
size_t count_vowels(const char *text);

/* Returns a static name for color codes 0, 1 and 2, or NULL for any other code. */
const char *color_name(int code);

/* Converts ASCII letters of text to upper case in place. */
void upper_in_place(char *text);

/* Returns the index of the first c in text, or -1. */
int find_char(const char *text, char c);

#endif
