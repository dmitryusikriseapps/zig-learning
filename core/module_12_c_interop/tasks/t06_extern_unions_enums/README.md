# T06: Extern Unions and Enums

## Description

Exchange a C value made of an enum tag and an untagged union, and convert it to and from a Zig tagged union.

## Requirements

- `c/values.c` is compiled into the task and defines `enum ValueKind`, `union ValuePayload` and `struct Value`, matched by `Kind`, `Payload` and `CValue`, and these functions; declare each one with `extern`, without `@import("c")`:
  - `struct Value value_from_int(int64_t number)`
  - `struct Value value_from_float(double number)`
  - `struct Value value_from_bytes(const uint8_t *bytes, size_t len)`, which copies at most 8 bytes and zeroes the rest
  - `int value_describe(const struct Value *value, char *buf, size_t len)`, which formats `value` into `buf` like `snprintf` and returns its result
  - `uint64_t value_raw_bits(const struct Value *value)`, which returns the 8 payload bytes as a native-endian integer
- `Kind` is non-exhaustive because C can store any `int` in it.
- `toC(value: Value) CValue` returns the C value built by `value_from_int`, `value_from_float` or `value_from_bytes`.
- `fromC(value: CValue) error{UnknownKind}!Value` returns the Zig value with the payload field that matches `kind`, or `error.UnknownKind` for a tag without a name.
- `describe(value: Value, buf: []u8) error{NoSpaceLeft}![]const u8` returns the text `value_describe` writes into `buf`. Output that does not fit together with its terminating `0` byte returns `error.NoSpaceLeft`.
- `rawBits(value: Value) u64` returns `value_raw_bits` of the C value of `value`.

## Docs

- [extern union](https://ziglang.org/documentation/0.17.1/#extern-union)
- [extern enum](https://ziglang.org/documentation/0.17.1/#extern-enum)
- [extern struct](https://ziglang.org/documentation/0.17.1/#extern-struct)
- [Non-exhaustive enum](https://ziglang.org/documentation/0.17.1/#Non-exhaustive-enum)
- [Tagged union](https://ziglang.org/documentation/0.17.1/#Tagged-union)
- [C Type Primitives](https://ziglang.org/documentation/0.17.1/#C-Type-Primitives)
- [@backingInt](https://ziglang.org/documentation/0.17.1/#backingInt)

## Done When

- `zig build test -Dmodule=12 -Dtask=06` passes.
