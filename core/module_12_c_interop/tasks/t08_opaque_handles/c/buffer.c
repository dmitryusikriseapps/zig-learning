#include <stdlib.h>
#include <string.h>

typedef struct Buffer {
    size_t len;
    size_t capacity;
    char *data;
} Buffer;

static int live_buffers = 0;

Buffer *buffer_new(size_t capacity) {
    if (capacity == 0) return NULL;
    Buffer *buffer = malloc(sizeof(Buffer));
    if (buffer == NULL) return NULL;
    buffer->data = malloc(capacity);
    if (buffer->data == NULL) {
        free(buffer);
        return NULL;
    }
    buffer->len = 0;
    buffer->capacity = capacity;
    live_buffers++;
    return buffer;
}

void buffer_free(Buffer *buffer) {
    if (buffer == NULL) return;
    free(buffer->data);
    free(buffer);
    live_buffers--;
}

int buffer_append(Buffer *buffer, const char *bytes, size_t len) {
    if (len > buffer->capacity - buffer->len) return -1;
    if (len > 0) memcpy(buffer->data + buffer->len, bytes, len);
    buffer->len += len;
    return 0;
}

size_t buffer_len(const Buffer *buffer) {
    return buffer->len;
}

size_t buffer_capacity(const Buffer *buffer) {
    return buffer->capacity;
}

const char *buffer_data(const Buffer *buffer) {
    return buffer->data;
}

void buffer_clear(Buffer *buffer) {
    buffer->len = 0;
}

int buffer_live_count(void) {
    return live_buffers;
}
