#include <inttypes.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

enum ValueKind {
    VALUE_INT = 1,
    VALUE_FLOAT = 2,
    VALUE_BYTES = 4,
};

union ValuePayload {
    int64_t int_value;
    double float_value;
    uint8_t bytes[8];
};

struct Value {
    enum ValueKind kind;
    union ValuePayload payload;
};

struct Value value_from_int(int64_t number) {
    struct Value value;
    memset(&value, 0, sizeof(value));
    value.kind = VALUE_INT;
    value.payload.int_value = number;
    return value;
}

struct Value value_from_float(double number) {
    struct Value value;
    memset(&value, 0, sizeof(value));
    value.kind = VALUE_FLOAT;
    value.payload.float_value = number;
    return value;
}

struct Value value_from_bytes(const uint8_t *bytes, size_t len) {
    struct Value value;
    memset(&value, 0, sizeof(value));
    value.kind = VALUE_BYTES;
    memcpy(value.payload.bytes, bytes, len < 8 ? len : 8);
    return value;
}

struct Value value_corrupt(void) {
    struct Value value;
    memset(&value, 0, sizeof(value));
    value.kind = (enum ValueKind)3;
    return value;
}

int value_describe(const struct Value *value, char *buf, size_t len) {
    const uint8_t *b = value->payload.bytes;
    switch (value->kind) {
        case VALUE_INT:
            return snprintf(buf, len, "int:%" PRId64, value->payload.int_value);
        case VALUE_FLOAT:
            return snprintf(buf, len, "float:%.2f", value->payload.float_value);
        case VALUE_BYTES:
            return snprintf(buf, len, "bytes:%02x%02x%02x%02x%02x%02x%02x%02x", b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7]);
        default:
            return snprintf(buf, len, "unknown:%d", (int)value->kind);
    }
}

uint64_t value_raw_bits(const struct Value *value) {
    uint64_t bits;
    memcpy(&bits, value->payload.bytes, sizeof(bits));
    return bits;
}
