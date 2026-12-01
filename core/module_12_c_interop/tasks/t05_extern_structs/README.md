# T05: Extern Structs

## Description

Share structs with C by value and by pointer, using `extern struct` types whose layout matches the C definitions.

## Requirements

- `c/shapes.c` is compiled into the task and defines `struct Point`, `struct Rect` and `struct Record`, matched by the `extern struct` types `Point`, `Rect` and `Record`, and these functions; declare each one with `extern`, without `@import("c")`:
  - `int64_t rect_area(const struct Rect *rect)`
  - `struct Point rect_center(struct Rect rect)`, which takes and returns structs by value
  - `void rect_translate(struct Rect *rect, struct Point delta)`
  - `void record_init(struct Record *out, uint8_t tag, uint32_t id, const char *name)`, which zeroes `out`, sets `tag` and `id`, and copies at most 7 bytes of `name`
  - `void record_set_flag(struct Record *record, unsigned bit)`
  - `size_t record_layout(size_t *offsets)`, which stores the offsets of `tag`, `id`, `flags` and `name` in `offsets[0..4]` and returns the size of `struct Record`
- `area(rect: Rect) i64` returns `rect_area`.
- `center(rect: Rect) Point` returns `rect_center`.
- `translate(rect: *Rect, dx: i32, dy: i32) void` moves `rect` with `rect_translate`.
- `makeRecord(tag: u8, id: u32, name: [:0]const u8) Record` returns a record filled by `record_init`.
- `setFlag(record: *Record, bit: u4) void` sets bit `bit` of `flags` with `record_set_flag`.
- `recordName(record: *const Record) []const u8` returns the bytes of `name` before its first `0` byte, or all 8 bytes when there is none.
- `layoutMatchesC() bool` returns whether the size of `Record` and the offsets of its fields equal the values from `record_layout`.

## Docs

- [extern struct](https://ziglang.org/documentation/0.17.1/#extern-struct)
- [struct](https://ziglang.org/documentation/0.17.1/#struct)
- [C](https://ziglang.org/documentation/0.17.1/#C)
- [Mixing Object Files](https://ziglang.org/documentation/0.17.1/#Mixing-Object-Files)
- [@offsetOf](https://ziglang.org/documentation/0.17.1/#offsetOf)
- [@sizeOf](https://ziglang.org/documentation/0.17.1/#sizeOf)
- [std.mem.sliceTo](https://ziglang.org/documentation/0.17.1/std/#std.mem.sliceTo)

## Done When

- `zig build test -Dmodule=12 -Dtask=05` passes.
