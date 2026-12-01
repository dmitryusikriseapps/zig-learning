#ifndef KVSTORE_API_H
#define KVSTORE_API_H

#include <stddef.h>

typedef struct KvStore KvStore;

typedef enum {
    KV_OK = 0,
    KV_NO_MEMORY = 1,
    KV_INVALID_KEY = 2,
    KV_FULL = 3,
} KvStatus;

/* Called for each entry in insertion order; a non-zero result stops the iteration. */
typedef int (*kv_visitor)(void *context, const char *key, const char *value);

/* Returns a store for at most max_entries entries, or NULL when max_entries is 0 or allocation fails. */
KvStore *kv_open(size_t max_entries);

/* Frees the store and every entry. NULL is ignored. */
void kv_close(KvStore *store);

/* Stores a copy of key and value. An existing key keeps its position and gets the new value.
   An empty key or a key containing '=' is KV_INVALID_KEY. A new key in a full store is KV_FULL.
   On any status other than KV_OK the store is unchanged. */
KvStatus kv_put(KvStore *store, const char *key, const char *value);

/* Returns the value of key, owned by the store and valid until the store next changes, or NULL. */
const char *kv_get(const KvStore *store, const char *key);

/* Removes key and returns 1, or returns 0 when it is missing. */
int kv_remove(KvStore *store, const char *key);

/* Returns the number of entries. */
size_t kv_count(const KvStore *store);

/* Calls visit for each entry in insertion order until it returns non-zero. */
void kv_each(const KvStore *store, kv_visitor visit, void *context);

/* Returns a malloc'd string with one "key=value\n" line per entry in insertion order, or NULL on failure.
   The caller frees it with kv_free_string. */
char *kv_serialize(const KvStore *store);

/* Frees a string returned by kv_serialize. NULL is ignored. */
void kv_free_string(char *text);

/* Returns the number of stores and serialized strings that are not freed yet. */
int kv_live_objects(void);

#endif
