# T04: Word Count Hash Map

## Description

Count words with a string-keyed hash map whose keys are either borrowed from the input or owned by the map.

## Requirements

- `pub const Counts = std.StringHashMapUnmanaged(u32);`
- Words are the maximal runs of bytes other than `' '` in `text`.
- `countWords(gpa: Allocator, text: []const u8) Allocator.Error!Counts` returns the number of occurrences of every word, case-sensitive. Its keys are slices of `text`; the caller frees the map with `deinit(gpa)`.
- `countWordsOwned(gpa: Allocator, text: []const u8) Allocator.Error!Counts` returns the number of occurrences of every word, ignoring ASCII case. Its keys are caller-owned lowercase copies; the caller frees the map with `freeOwned`.
- `freeOwned(gpa: Allocator, counts: *Counts) void` frees every key of `counts` and then the map itself.
- `mostFrequent(counts: *const Counts) ?[]const u8` returns the word with the highest count, choosing the lexicographically smallest word on ties, or `null` when `counts` is empty.
- `countWords` and `countWordsOwned` return `error.OutOfMemory` when an allocation fails and leak nothing.

## Docs

- [std.StringHashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.StringHashMapUnmanaged)
- [std.HashMapUnmanaged](https://ziglang.org/documentation/0.17.1/std/#std.HashMapUnmanaged)
- [std.mem.tokenizeScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.tokenizeScalar)
- [std.mem.order](https://ziglang.org/documentation/0.17.1/std/#std.mem.order)
- [std.ascii.allocLowerString](https://ziglang.org/documentation/0.17.1/std/#std.ascii.allocLowerString)
- [Lifetime and Ownership](https://ziglang.org/documentation/0.17.1/#Lifetime-and-Ownership)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Done When

- `zig build test -Dmodule=07 -Dtask=04` passes.
