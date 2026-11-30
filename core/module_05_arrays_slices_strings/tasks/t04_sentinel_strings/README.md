# T04: Sentinel Strings

## Description

Measure, convert and build zero-terminated strings.

## Requirements

- `cStringLength(ptr: [*:0]const u8) usize` returns the number of bytes before the terminating `0`.
- `toSlice(ptr: [*:0]const u8) [:0]const u8` returns a zero-terminated slice over the same bytes as `ptr`, without copying.
- `totalLength(strings: []const [*:0]const u8) usize` returns the sum of the lengths of all `strings`.
- `beforeTerminator(buffer: []const u8) []const u8` returns the part of `buffer` before its first `0` byte, or all of `buffer` when it contains no `0`.
- `copyZ(source: []const u8, out: []u8) error{NoSpaceLeft}![:0]u8` copies `source` into `out` followed by a `0` byte and returns the copy as a zero-terminated slice of `out` with length `source.len`.
- `copyZ` returns `error.NoSpaceLeft` when `out.len < source.len + 1` and leaves `out` unchanged.
- Callers guarantee that `source` contains no `0` byte.

## Docs

- [Sentinel-Terminated Pointers](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Pointers)
- [Sentinel-Terminated Slices](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Slices)
- [Sentinel-Terminated Arrays](https://ziglang.org/documentation/0.17.1/#Sentinel-Terminated-Arrays)
- [String Literals and Unicode Code Point Literals](https://ziglang.org/documentation/0.17.1/#String-Literals-and-Unicode-Code-Point-Literals)
- [@memcpy](https://ziglang.org/documentation/0.17.1/#memcpy)
- [std.mem.len](https://ziglang.org/documentation/0.17.1/std/#std.mem.len)
- [std.mem.span](https://ziglang.org/documentation/0.17.1/std/#std.mem.span)
- [std.mem.sliceTo](https://ziglang.org/documentation/0.17.1/std/#std.mem.sliceTo)

## Done When

- `zig build test -Dmodule=05 -Dtask=04` passes.
