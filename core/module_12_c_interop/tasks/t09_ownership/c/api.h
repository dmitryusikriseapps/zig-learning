#ifndef OWNERSHIP_API_H
#define OWNERSHIP_API_H

#include <stddef.h>

/* Returns a malloc'd string of the words joined by separator, or NULL on failure.
   The caller frees it with text_free. */
char *text_join(const char *const *words, size_t count, char separator);

/* Returns a malloc'd string of text repeated times times, or NULL on failure.
   The caller frees it with text_free. */
char *text_repeat(const char *text, size_t times);

/* Frees a string returned by text_join or text_repeat. NULL is ignored. */
void text_free(char *text);

/* Takes ownership of a string allocated with malloc, returns its length and frees it with free. */
size_t text_consume(char *text);

/* Returns the number of strings returned by text_join and text_repeat that are not freed yet. */
int text_live_count(void);

#endif
