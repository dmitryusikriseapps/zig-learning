# T04: Fuzz Properties

## Description

Write an input generator and three properties of a run-length codec in the form that
`std.testing.fuzz` runs, so that they hold for a correct codec and catch buggy ones.

## Requirements

- `Codec` (given) holds an `encode` and a `decode` function. A correct codec encodes every maximal
  run of equal bytes as pairs `(count, byte)` with `count` from 1 to 255, splitting longer runs into
  pairs of 255 first; `decode` writes `count` copies of `byte` for every pair. The task tests pass
  correct and buggy codecs to the properties.
- `generate(smith: *std.testing.Smith, buffer: []u8) []u8` fills the start of `buffer` with runs and
  returns the filled part. It loops while the filled length is below `buffer.len` (checked first)
  and `smith.eos()` returns `false`; each iteration draws a byte with `smith.value(u8)` and a run
  length with `smith.valueRangeAtMost(u16, 1, 600)`, in that order, and appends that many copies of
  the byte, limited to the free space of `buffer`.
- Each property has the signature `fn (codec: Codec, smith: *std.testing.Smith) anyerror!void` that
  `std.testing.fuzz` expects, draws its inputs with `generate` into buffers of `max_input` bytes,
  and reports a violation only by returning its error, without printing anything:
  - `roundTrip` encodes one input, decodes the result and returns `error.RoundTripMismatch` when
    `decode` fails or the decoded bytes differ from the input.
  - `canonical` encodes one input and returns `error.NotCanonical` when the encoding has an odd
    length, a count of `0`, or a pair whose byte equals the byte of the previous pair although the
    previous count is not 255.
  - `concatenation` generates two inputs, in that order, encodes each, decodes the concatenation of
    both encodings in one call and returns `error.ConcatenationMismatch` when `decode` fails or the
    result differs from the concatenation of the inputs.
- The task tests run the properties with `std.testing.fuzz(codec, property, .{ .corpus = ... })` and
  also call `generate` and the properties directly with a `Smith` made from known bytes. Without the
  fuzzer, `std.testing.fuzz` runs the property once per corpus entry and once with an empty input.
- In a project whose `build.zig` has a `test` step, `zig build test --fuzz` runs every test that
  calls `std.testing.fuzz`, such as
  `test "fuzz round trip" { try std.testing.fuzz(codec, roundTrip, .{}); }`, with inputs that the
  fuzzer generates until it finds a failure or is stopped; `--fuzz=10K` stops after 10 000 runs. The
  task tests don't use the fuzzer.

## Docs

- [Zig Test](https://ziglang.org/documentation/0.17.1/#Zig-Test)
- [The Testing Namespace](https://ziglang.org/documentation/0.17.1/#The-Testing-Namespace)
- [std.testing.fuzz](https://ziglang.org/documentation/0.17.1/std/#std.testing.fuzz)
- [std.testing.FuzzInputOptions](https://ziglang.org/documentation/0.17.1/std/#std.testing.FuzzInputOptions)
- [std.testing.Smith](https://ziglang.org/documentation/0.17.1/std/#std.testing.Smith)
- [std.testing.Smith.eos](https://ziglang.org/documentation/0.17.1/std/#std.testing.Smith.eos)
- [std.testing.Smith.value](https://ziglang.org/documentation/0.17.1/std/#std.testing.Smith.value)
- [std.testing.Smith.valueRangeAtMost](https://ziglang.org/documentation/0.17.1/std/#std.testing.Smith.valueRangeAtMost)
- [std.mem.eql](https://ziglang.org/documentation/0.17.1/std/#std.mem.eql)

## Done When

- `zig build test -Dmodule=16 -Dtask=04` passes.
