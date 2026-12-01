# T03: C Strings

## Description

Pass Zig strings to C functions that expect zero-terminated strings, and turn C strings back into Zig slices.

## Requirements

- `c/api.h` declares the C functions and is available as `@import("c")`.
- `countVowels(text: [:0]const u8) usize` returns `count_vowels(text)` without allocating.
- `countVowelsAlloc(gpa: Allocator, text: []const u8) Allocator.Error!usize` returns `count_vowels` of a zero-terminated copy of `text` and frees the copy before returning. C stops at the first `0` byte of `text`.
- `colorName(code: i32) ?[]const u8` returns the static string of `color_name(code)` as a slice, or `null` when C returns `NULL`.
- `upperCopy(gpa: Allocator, text: []const u8) Allocator.Error![:0]u8` returns a caller-owned zero-terminated copy of `text` converted by `upper_in_place`. `text` is not changed.
- `findChar(text: [:0]const u8, char: u8) ?usize` returns the index from `find_char`, or `null` when C returns `-1`.
- `cLength(text: [*:0]const u8) usize` returns the number of bytes before the terminating `0`.
- Every function that allocates returns `error.OutOfMemory` when an allocation fails and leaks nothing.

## Docs

- [C](https://ziglang.org/documentation/0.17.1/#C)
- [C Translation CLI](https://ziglang.org/documentation/0.17.1/#C-Translation-CLI)
- [Sentinel-Terminated Pointers](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Pointers)
- [Sentinel-Terminated Slices](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Slices)
- [Optional Pointers](https://ziglang.org/documentation/0.17.1/#Optional-Pointers)
- [std.mem.span](https://ziglang.org/documentation/0.17.1/std/#std.mem.span)
- [std.mem.sliceTo](https://ziglang.org/documentation/0.17.1/std/#std.mem.sliceTo)
- [std.mem.len](https://ziglang.org/documentation/0.17.1/std/#std.mem.len)
- [std.mem.Allocator.dupeSentinel](https://ziglang.org/documentation/0.17.1/std/#std.mem.Allocator.dupeSentinel)

## Done When

- `zig build test -Dmodule=12 -Dtask=03` passes.
