# T01: Bitset Words

## Description

Store a set of positions as bits in `u64` words and answer counting and search queries with `@popCount`, `@ctz` and `@clz`.

## Requirements

- Position `p` is bit `p % 64` of `words[p / 64]`; bit `0` is the least significant bit. A slice of `n` words holds positions `0` to `64 * n - 1`.
- `count(words: []const u64) usize` returns the number of set bits.
- `rank(words: []const u64, index: usize) usize` returns the number of set bits at positions below `index`. Callers guarantee `index <= 64 * words.len`.
- `firstSet(words: []const u64, from: usize) ?usize` returns the lowest set position that is `from` or higher, or `null` when there is none. `from` may be past the last position.
- `firstUnset(words: []const u64, from: usize) ?usize` returns the lowest unset position that is `from` or higher, or `null` when there is none. `from` may be past the last position.
- `lastSet(words: []const u64) ?usize` returns the highest set position, or `null` when no bit is set.
- `select(words: []const u64, n: usize) ?usize` returns the position of the set bit with zero-based rank `n`, or `null` when fewer than `n + 1` bits are set.
- `collect(words: []const u64, out: []usize) []usize` writes every set position in ascending order into `out` and returns the filled part. Callers guarantee `out` is large enough.
- Every function looks at whole words: it skips empty words, never loops over the bits of a word one by one, and visits a set bit only to report it.

## Docs

- [@popCount](https://ziglang.org/documentation/0.17.1/#popCount)
- [@ctz](https://ziglang.org/documentation/0.17.1/#ctz)
- [@clz](https://ziglang.org/documentation/0.17.1/#clz)
- [Table of Operators](https://ziglang.org/documentation/0.17.1/#Table-of-Operators)
- [@intCast](https://ziglang.org/documentation/0.17.1/#intCast)
- [std.bit_set](https://ziglang.org/documentation/0.17.1/std/#std.bit_set)

## Done When

- `zig build test -Dmodule=14 -Dtask=01` passes.
