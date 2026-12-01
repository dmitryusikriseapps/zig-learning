#include <stddef.h>
#include <stdint.h>
#include <string.h>

struct Point {
    int32_t x;
    int32_t y;
};

struct Rect {
    struct Point min;
    struct Point max;
};

struct Record {
    uint8_t tag;
    uint32_t id;
    uint16_t flags;
    char name[8];
};

int64_t rect_area(const struct Rect *rect) {
    int64_t width = (int64_t)rect->max.x - rect->min.x;
    int64_t height = (int64_t)rect->max.y - rect->min.y;
    return width * height;
}

struct Point rect_center(struct Rect rect) {
    struct Point center;
    center.x = (int32_t)(((int64_t)rect.min.x + rect.max.x) / 2);
    center.y = (int32_t)(((int64_t)rect.min.y + rect.max.y) / 2);
    return center;
}

void rect_translate(struct Rect *rect, struct Point delta) {
    rect->min.x += delta.x;
    rect->min.y += delta.y;
    rect->max.x += delta.x;
    rect->max.y += delta.y;
}

void record_init(struct Record *out, uint8_t tag, uint32_t id, const char *name) {
    memset(out, 0, sizeof(*out));
    out->tag = tag;
    out->id = id;
    strncpy(out->name, name, sizeof(out->name) - 1);
}

void record_set_flag(struct Record *record, unsigned bit) {
    record->flags = (uint16_t)(record->flags | (1u << bit));
}

/* Stores the offsets of tag, id, flags and name in offsets[0..3] and returns sizeof(struct Record). */
size_t record_layout(size_t *offsets) {
    offsets[0] = offsetof(struct Record, tag);
    offsets[1] = offsetof(struct Record, id);
    offsets[2] = offsetof(struct Record, flags);
    offsets[3] = offsetof(struct Record, name);
    return sizeof(struct Record);
}
