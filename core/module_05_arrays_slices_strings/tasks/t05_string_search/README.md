# T05: String Search

## Description

Search, cut and split strings with `std.mem`.

## Requirements

- `contains(haystack: []const u8, needle: []const u8) bool` returns whether `needle` occurs in `haystack`; an empty `needle` always occurs.
- `countOccurrences(haystack: []const u8, needle: []const u8) usize` returns the number of non-overlapping occurrences of `needle`, scanning from the left. Callers guarantee `needle` is not empty.
- `stripPrefix(text: []const u8, prefix: []const u8) []const u8` returns `text` without `prefix` when `text` starts with `prefix`, otherwise `text`.
- `fileExtension(path: []const u8) ?[]const u8` returns the part of `path` after its last `.`, or `null` when `path` contains no `.`.
- `nthField(line: []const u8, delimiter: u8, n: usize) ?[]const u8` returns field `n` (zero-based) of `line` split on every `delimiter`, keeping empty fields, or `null` when there are fewer than `n + 1` fields.
- `longestToken(text: []const u8, delimiter: u8) []const u8` returns the longest non-empty run of bytes between `delimiter`s; ties return the first; returns an empty slice when there is none.
- Every returned slice points into the input.

## Docs

- [Slices](https://ziglang.org/documentation/0.17.1/#Slices)
- [std.mem.find](https://ziglang.org/documentation/0.17.1/std/#std.mem.find)
- [std.mem.findScalarLast](https://ziglang.org/documentation/0.17.1/std/#std.mem.findScalarLast)
- [std.mem.count](https://ziglang.org/documentation/0.17.1/std/#std.mem.count)
- [std.mem.startsWith](https://ziglang.org/documentation/0.17.1/std/#std.mem.startsWith)
- [std.mem.splitScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.splitScalar)
- [std.mem.tokenizeScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.tokenizeScalar)
- [std.mem.SplitIterator](https://ziglang.org/documentation/0.17.1/std/#std.mem.SplitIterator)
- [std.mem.TokenIterator](https://ziglang.org/documentation/0.17.1/std/#std.mem.TokenIterator)

## Done When

- `zig build test -Dmodule=05 -Dtask=05` passes.
