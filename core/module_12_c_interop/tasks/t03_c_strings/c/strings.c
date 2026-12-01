#include "api.h"

size_t count_vowels(const char *text) {
    size_t count = 0;
    for (; *text != '\0'; text++) {
        switch (*text) {
            case 'a': case 'e': case 'i': case 'o': case 'u':
            case 'A': case 'E': case 'I': case 'O': case 'U':
                count++;
                break;
            default:
                break;
        }
    }
    return count;
}

const char *color_name(int code) {
    switch (code) {
        case 0: return "red";
        case 1: return "green";
        case 2: return "blue";
        default: return NULL;
    }
}

void upper_in_place(char *text) {
    for (; *text != '\0'; text++) {
        if (*text >= 'a' && *text <= 'z') *text = (char)(*text - 'a' + 'A');
    }
}

int find_char(const char *text, char c) {
    for (int i = 0; text[i] != '\0'; i++) {
        if (text[i] == c) return i;
    }
    return -1;
}
