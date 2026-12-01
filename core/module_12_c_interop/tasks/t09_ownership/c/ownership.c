#include <stdlib.h>
#include <string.h>

#include "api.h"

static int live_texts = 0;

char *text_join(const char *const *words, size_t count, char separator) {
    size_t total = 1;
    for (size_t i = 0; i < count; i++) total += strlen(words[i]) + (i > 0 ? 1 : 0);
    char *result = malloc(total);
    if (result == NULL) return NULL;
    char *out = result;
    for (size_t i = 0; i < count; i++) {
        if (i > 0) *out++ = separator;
        size_t len = strlen(words[i]);
        memcpy(out, words[i], len);
        out += len;
    }
    *out = '\0';
    live_texts++;
    return result;
}

char *text_repeat(const char *text, size_t times) {
    size_t len = strlen(text);
    if (len != 0 && times > ((size_t)-1 - 1) / len) return NULL;
    char *result = malloc(len * times + 1);
    if (result == NULL) return NULL;
    for (size_t i = 0; i < times; i++) memcpy(result + i * len, text, len);
    result[len * times] = '\0';
    live_texts++;
    return result;
}

void text_free(char *text) {
    if (text == NULL) return;
    free(text);
    live_texts--;
}

size_t text_consume(char *text) {
    size_t len = strlen(text);
    free(text);
    return len;
}

int text_live_count(void) {
    return live_texts;
}
