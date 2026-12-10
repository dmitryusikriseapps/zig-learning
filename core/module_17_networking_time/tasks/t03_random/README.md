# T03: Random Numbers

## Description

Draw reproducible values from a seeded `std.Random.DefaultPrng` without modulo bias, seed it from
`io.random`, and make tokens from `io.randomSecure`.

## Requirements

- `seededPrng(io: std.Io) std.Random.DefaultPrng` fills 8 bytes with `io.random`, reads them as a
  little-endian `u64` and returns a `DefaultPrng` initialized with that seed.
- `sequence(seed: u64, bound: u32, out: []u32) void` creates a `DefaultPrng` from `seed` and fills
  `out`, in order, with `uintLessThan(u32, bound)` of its `std.Random` interface, so the same seed
  always gives the same values. Callers guarantee `bound > 0`.
- `rollDice(r: std.Random, count: u32, sides: u32) u64` returns the sum of `count` rolls of a die
  with the faces `1` to `sides`, each drawn with `intRangeAtMost`. Callers guarantee `sides > 0`.
- `uniform(r: std.Random, min: f64, max: f64) f64` returns `min + f * (max - min)` for
  `f = r.float(f64)` in `[0, 1)`.
- `pickWeighted(r: std.Random, weights: []const u32) ?usize` returns index `i` with probability
  `weights[i]` divided by the sum of all weights, or `null` when the sum is zero (including no
  weights). The sum is computed as a `u64`, so weights up to `std.math.maxInt(u32)` do not overflow,
  and one value is drawn below it with `uintLessThan`.
- `permutation(r: std.Random, gpa: std.mem.Allocator, n: usize) std.mem.Allocator.Error![]u32`
  allocates `n` values `0`, `1`, …, `n - 1`, shuffles them with `r.shuffle` and returns them, owned
  by the caller.
- `secureToken(io: std.Io, comptime len: usize) std.Io.RandomSecureError![2 * len]u8` fills `len`
  bytes with `io.randomSecure` and returns them as lowercase hex digits, two per byte. It returns
  `error.EntropyUnavailable` when the `Io` has no entropy source.
- Never reduce a random integer with `%` to a range: that favors small values whenever the range
  does not divide the generator's range evenly.

## Docs

- [std.Random](https://ziglang.org/documentation/0.17.1/std/#std.Random)
- [std.Random.DefaultPrng](https://ziglang.org/documentation/0.17.1/std/#std.Random.DefaultPrng)
- [std.Random.Xoshiro256](https://ziglang.org/documentation/0.17.1/std/#std.Random.Xoshiro256)
- [std.Random.uintLessThan](https://ziglang.org/documentation/0.17.1/std/#std.Random.uintLessThan)
- [std.Random.intRangeAtMost](https://ziglang.org/documentation/0.17.1/std/#std.Random.intRangeAtMost)
- [std.Random.float](https://ziglang.org/documentation/0.17.1/std/#std.Random.float)
- [std.Random.shuffle](https://ziglang.org/documentation/0.17.1/std/#std.Random.shuffle)
- [std.Io.random](https://ziglang.org/documentation/0.17.1/std/#std.Io.random)
- [std.Io.randomSecure](https://ziglang.org/documentation/0.17.1/std/#std.Io.randomSecure)
- [std.Io.RandomSecureError](https://ziglang.org/documentation/0.17.1/std/#std.Io.RandomSecureError)
- [std.mem.readInt](https://ziglang.org/documentation/0.17.1/std/#std.mem.readInt)
- [std.fmt.bytesToHex](https://ziglang.org/documentation/0.17.1/std/#std.fmt.bytesToHex)

## Done When

- `zig build test -Dmodule=17 -Dtask=03` passes.
