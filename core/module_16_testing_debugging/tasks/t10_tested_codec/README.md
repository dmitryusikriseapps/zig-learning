# T10: Tested Codec

## Description

Implement a percent-encoding codec, then write its test suite yourself, with unit tests and a fuzz
round-trip test, so that it passes on your implementation and catches every given mutant of it.

## Requirements

First complete `solution.zig`, which the ready tests in `solution_test.zig` check:

- `isUnreserved(c: u8) bool` returns whether `c` is an ASCII letter, an ASCII digit, `-`, `.`, `_`
  or `~`.
- `encodedLen(input: []const u8) usize` returns the length of the encoding of `input`: 1 per
  unreserved byte and 3 per other byte.
- `encode(input: []const u8, out: []u8) error{NoSpaceLeft}![]u8` writes the encoding of `input` to
  the start of `out` and returns it: unreserved bytes as they are, every other byte as `%` followed
  by two uppercase hex digits, e.g. `a b/` becomes `a%20b%2F`. When `out` is shorter than the
  encoding, it returns `error.NoSpaceLeft` without writing to `out`.
- `decode(input: []const u8, out: []u8) error{InvalidEscape}![]u8` writes the decoded bytes to the
  start of `out` and returns them: `%` followed by two hex digits of either case becomes that byte,
  every other byte, including `+`, stays as it is. A `%` that is not followed by two hex digits
  returns `error.InvalidEscape`. Callers guarantee `out.len >= input.len`.

Then write `project/tests.zig`; don't edit the other files of `project/`:

- `tests.zig` reaches the codec only through `@import("codec")`. With `codec` resolved to
  `../solution.zig`, every test passes and none is skipped.
- At least one test calls `std.testing.fuzz` with a property that draws an input from the
  `std.testing.Smith` (e.g. with `smith.slice`) and checks that decoding its encoding gives it back
  and that `encodedLen` matches the encoding. Give it a corpus with inputs that matter. Run it with
  the fuzzer from `project/` with `zig build test --fuzz=100K`.
- Each file in `project/mutants/` is a _mutant_ that wraps `../solution.zig`, imported as `real`,
  and changes the behavior of one function, as its first line describes. With `codec` resolved to
  any mutant, at least one test fails (or the test binary crashes or hangs).
- Run the tests from `project/` with `zig build test`, or against a mutant with
  `zig build test -Dmutant=m01_lowercase_hex`. The task tests run the equivalent of
  `zig test --dep codec -Mroot=tests.zig -Mcodec=../solution.zig`, and for every mutant
  `zig test --dep codec -Mroot=tests.zig --dep real -Mcodec=mutants/<name>.zig -Mreal=../solution.zig`,
  and require the line `1 fuzz tests found.` (or a higher count) in the output for `solution.zig`.
- The helpers of T01 and the properties of T04 are good models; copy what you need into `tests.zig`,
  since a module can only import files inside its own folder.

## Docs

- [Zig Test](https://ziglang.org/documentation/0.17.1/#Zig-Test)
- [Test Declarations](https://ziglang.org/documentation/0.17.1/#Test-Declarations)
- [The Testing Namespace](https://ziglang.org/documentation/0.17.1/#The-Testing-Namespace)
- [std.testing.fuzz](https://ziglang.org/documentation/0.17.1/std/#std.testing.fuzz)
- [std.testing.Smith.slice](https://ziglang.org/documentation/0.17.1/std/#std.testing.Smith.slice)
- [std.testing.expectEqualSlices](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectEqualSlices)
- [std.testing.expectError](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectError)
- [std.ascii.isAlphanumeric](https://ziglang.org/documentation/0.17.1/std/#std.ascii.isAlphanumeric)
- [std.fmt.charToDigit](https://ziglang.org/documentation/0.17.1/std/#std.fmt.charToDigit)

## Done When

- `zig build test -Dmodule=16 -Dtask=10` passes.
