# T12: Ordered Maps

## Description

Keep settings in file order with an array hash map, and count and collect enum values with
`std.EnumArray` and `std.EnumSet`.

## Requirements

- `std.array_hash_map.String(V)` and `std.array_hash_map.Auto(K, V)` are unmanaged hash maps that
  store their entries in arrays in insertion order: `keys()` and `values()` return them as slices,
  `getIndex` returns the position of a key, and iteration follows that order.
- `Settings` has the field `map: std.array_hash_map.String([]const u8) = .empty`, and
  `deinit(self: *Settings, gpa: Allocator) void` frees it.
- `parse(gpa: Allocator, text: []const u8) ParseError!Settings` reads `text` line by line (lines are
  separated by `'\n'`). Empty lines and lines starting with `'#'` are skipped. Every other line is
  `key=value`, split at its first `'='`; a line without `'='` or with an empty key returns
  `error.InvalidLine`, and values may be empty. Keys and values are slices of `text`. A repeated key
  keeps the position of its first line and gets the value of its last line. `ParseError` is
  `Allocator.Error || error{InvalidLine}`.
- `parse` returns `error.OutOfMemory` when an allocation fails and leaks nothing on any error.
- `count(self: *const Settings) usize` returns the number of settings,
  `get(self: *const Settings, key: []const u8) ?[]const u8` the value of `key` or `null`, and
  `indexOf(self: *const Settings, key: []const u8) ?usize` the position of `key` or `null`.
- `keyAt(self: *const Settings, index: usize) []const u8` and
  `valueAt(self: *const Settings, index: usize) []const u8` return the key and the value at position
  `index`. Callers guarantee `index < count()`.
- `removeKeepOrder(self: *Settings, key: []const u8) bool` removes `key` and keeps the order of the
  other settings (`orderedRemove`, `O(n)`). `removeFast(self: *Settings, key: []const u8) bool`
  removes `key` by moving the last setting into its position (`swapRemove`, `O(1)`). Both return
  whether `key` existed.
- `sortByKey(self: *Settings) void` sorts the settings by key, bytewise ascending, with the map's
  own `sort` method so that lookups keep working. `sort` takes a context value whose
  `lessThan(ctx, a_index: usize, b_index: usize) bool` method compares two entries by their
  positions; write a small struct that holds the keys slice and has that method.
- `render(self: *const Settings, gpa: Allocator) Allocator.Error![]u8` returns a caller-owned string
  with one `key=value\n` line per setting in their current order, and returns `error.OutOfMemory`
  when an allocation fails.
- `uniqueInOrder(gpa: Allocator, values: []const u32) Allocator.Error![]u32` returns a caller-owned
  slice of the distinct values of `values` in order of their first occurrence, using a
  `std.array_hash_map.Auto(u32, void)` as an ordered set. It frees all temporary memory, and returns
  `error.OutOfMemory` when an allocation fails without leaking.
- `histogram(levels: []const Level) std.EnumArray(Level, u32)` returns the number of occurrences of
  every `Level` in `levels`, `0` for absent levels.
- `mostCommon(counts: *const std.EnumArray(Level, u32)) ?Level` returns the level with the highest
  count, the one declared first on ties, or `null` when every count is `0`. The iterator of
  `std.EnumSet(Level).full` visits every level in declaration order.
- `levelsPresent(levels: []const Level) std.EnumSet(Level)` returns the set of levels that occur in
  `levels`; `levelsMissing(levels: []const Level) std.EnumSet(Level)` returns the set of levels that
  do not.

## Docs

- [std.array_hash_map](https://ziglang.org/documentation/0.17.1/std/#std.array_hash_map)
- [std.array_hash_map.String](https://ziglang.org/documentation/0.17.1/std/#std.array_hash_map.String)
- [std.array_hash_map.Auto](https://ziglang.org/documentation/0.17.1/std/#std.array_hash_map.Auto)
- [std.array_hash_map.Custom](https://ziglang.org/documentation/0.17.1/std/#std.array_hash_map.Custom)
- [std.EnumArray](https://ziglang.org/documentation/0.17.1/std/#std.EnumArray)
- [std.EnumSet](https://ziglang.org/documentation/0.17.1/std/#std.EnumSet)
- [std.mem.splitScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.splitScalar)
- [std.mem.indexOfScalar](https://ziglang.org/documentation/0.17.1/std/#std.mem.indexOfScalar)
- [std.mem.lessThan](https://ziglang.org/documentation/0.17.1/std/#std.mem.lessThan)
- [errdefer](https://ziglang.org/documentation/0.17.1/#errdefer)

## Done When

- `zig build test -Dmodule=07 -Dtask=12` passes.
