#include <stdlib.h>
#include <string.h>

#include "api.h"

typedef struct {
    char *key;
    char *value;
} KvEntry;

struct KvStore {
    KvEntry *entries;
    size_t count;
    size_t max_entries;
};

static int live_objects = 0;

static char *copy_string(const char *text) {
    size_t len = strlen(text);
    char *copy = malloc(len + 1);
    if (copy != NULL) memcpy(copy, text, len + 1);
    return copy;
}

static KvEntry *find_entry(const KvStore *store, const char *key) {
    for (size_t i = 0; i < store->count; i++) {
        if (strcmp(store->entries[i].key, key) == 0) return &store->entries[i];
    }
    return NULL;
}

KvStore *kv_open(size_t max_entries) {
    if (max_entries == 0 || max_entries > ((size_t)-1) / sizeof(KvEntry)) return NULL;
    KvStore *store = malloc(sizeof(KvStore));
    if (store == NULL) return NULL;
    store->entries = malloc(max_entries * sizeof(KvEntry));
    if (store->entries == NULL) {
        free(store);
        return NULL;
    }
    store->count = 0;
    store->max_entries = max_entries;
    live_objects++;
    return store;
}

void kv_close(KvStore *store) {
    if (store == NULL) return;
    for (size_t i = 0; i < store->count; i++) {
        free(store->entries[i].key);
        free(store->entries[i].value);
    }
    free(store->entries);
    free(store);
    live_objects--;
}

KvStatus kv_put(KvStore *store, const char *key, const char *value) {
    if (key[0] == '\0' || strchr(key, '=') != NULL) return KV_INVALID_KEY;
    KvEntry *existing = find_entry(store, key);
    if (existing == NULL && store->count == store->max_entries) return KV_FULL;
    char *value_copy = copy_string(value);
    if (value_copy == NULL) return KV_NO_MEMORY;
    if (existing != NULL) {
        free(existing->value);
        existing->value = value_copy;
        return KV_OK;
    }
    char *key_copy = copy_string(key);
    if (key_copy == NULL) {
        free(value_copy);
        return KV_NO_MEMORY;
    }
    store->entries[store->count].key = key_copy;
    store->entries[store->count].value = value_copy;
    store->count++;
    return KV_OK;
}

const char *kv_get(const KvStore *store, const char *key) {
    KvEntry *entry = find_entry(store, key);
    return entry == NULL ? NULL : entry->value;
}

int kv_remove(KvStore *store, const char *key) {
    KvEntry *entry = find_entry(store, key);
    if (entry == NULL) return 0;
    free(entry->key);
    free(entry->value);
    size_t index = (size_t)(entry - store->entries);
    memmove(&store->entries[index], &store->entries[index + 1], (store->count - index - 1) * sizeof(KvEntry));
    store->count--;
    return 1;
}

size_t kv_count(const KvStore *store) {
    return store->count;
}

void kv_each(const KvStore *store, kv_visitor visit, void *context) {
    for (size_t i = 0; i < store->count; i++) {
        if (visit(context, store->entries[i].key, store->entries[i].value) != 0) return;
    }
}

char *kv_serialize(const KvStore *store) {
    size_t total = 1;
    for (size_t i = 0; i < store->count; i++) {
        total += strlen(store->entries[i].key) + strlen(store->entries[i].value) + 2;
    }
    char *text = malloc(total);
    if (text == NULL) return NULL;
    char *out = text;
    for (size_t i = 0; i < store->count; i++) {
        size_t key_len = strlen(store->entries[i].key);
        size_t value_len = strlen(store->entries[i].value);
        memcpy(out, store->entries[i].key, key_len);
        out += key_len;
        *out++ = '=';
        memcpy(out, store->entries[i].value, value_len);
        out += value_len;
        *out++ = '\n';
    }
    *out = '\0';
    live_objects++;
    return text;
}

void kv_free_string(char *text) {
    if (text == NULL) return;
    free(text);
    live_objects--;
}

int kv_live_objects(void) {
    return live_objects;
}
