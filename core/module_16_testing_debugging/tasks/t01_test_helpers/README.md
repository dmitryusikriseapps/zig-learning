# T01: Test Helpers

## Description

Write expectation helpers in the style of `std.testing` that return the same test errors but write
their diagnostics to a given writer instead of stderr, so that the diagnostics themselves can be
tested.

## Requirements

- Every helper takes `out: *std.Io.Writer` first, returns without writing anything when the check
  passes, and writes exactly one message line ending in `\n` before returning its test error when it
  fails. A failing write returns `error.WriteFailed`. None of them prints to stderr, so they don't
  call the printing helpers of `std.testing`.
- `expectEqualDeep(out: *std.Io.Writer, expected: anytype, actual: @TypeOf(expected)) error{ TestExpectedEqual, WriteFailed }!void`
  compares values deeply and returns `error.TestExpectedEqual` at the first difference, visiting
  struct fields in declaration order and elements by index:
  - `void` values are always equal. `bool`, integer, float and enum values compare with `==`; a
    difference writes `<path>: expected <e>, found <a>` with both values formatted with `{any}`.
  - Optionals: when exactly one is `null`, writes `<path>: expected null, found non-null` or
    `<path>: expected non-null, found null`; when both have payloads, compares them at `<path>.?`.
  - Arrays and slices compare element `i` at `<path>[i]`. Slices compare contents, not addresses,
    and a length difference is checked first and writes `<path>: expected length <e>, found <a>`.
  - Single-item pointers compare their pointees at `<path>.*`. Structs compare field `name` at
    `<path>.name`.
  - Tagged unions with different active tags write `<path>: expected tag <e>, found tag <a>` with
    the tag names; otherwise their payloads compare at `<path>.<tag>`.
  - The path of the whole value is `value`, e.g. `value.items[1].name[0]`. Callers guarantee that
    only these types occur and that every path fits in 256 bytes.
- `expectApproxEqAbs(out: *std.Io.Writer, expected: f64, actual: f64, tolerance: f64) error{ TestExpectedApproxEqAbs, WriteFailed }!void`
  passes when the values are equal or `|expected - actual| <= tolerance`, and never when either is
  NaN. A failure writes `actual <a>, not within absolute tolerance <t> of expected <e>` with `{d}`.
  Callers guarantee `tolerance >= 0`.
- `expectApproxEqRel(out: *std.Io.Writer, expected: f64, actual: f64, tolerance: f64) error{ TestExpectedApproxEqRel, WriteFailed }!void`
  passes when the values are equal or
  `|expected - actual| <= max(|expected|, |actual|) * tolerance`, and never when either is NaN. A
  failure writes `actual <a>, not within relative tolerance <t> of expected <e>` with `{d}`. Callers
  guarantee `tolerance > 0`.
- `expectEqualSlices(out: *std.Io.Writer, comptime T: type, expected: []const T, actual: []const T) error{ TestExpectedEqual, WriteFailed }!void`
  compares elements with `==`. The first differing index `i` within the shorter length writes
  `slices differ at index <i>: expected <e>, found <a>` with `{any}`; when one slice is a prefix of
  the other it writes `slices differ in length: expected <e>, found <a>`.
- `expectStringStartsWith(out: *std.Io.Writer, actual: []const u8, prefix: []const u8) error{ TestExpectedStartsWith, WriteFailed }!void`
  fails with `"<actual>" does not start with "<prefix>"`.
- `expectError(out: *std.Io.Writer, expected_error: anyerror, actual_error_union: anytype) error{ TestExpectedError, TestUnexpectedError, WriteFailed }!void`
  passes when `actual_error_union` is `expected_error`. A payload writes
  `expected error.<E>, found a value` and returns `error.TestExpectedError`; another error writes
  `expected error.<E>, found error.<A>` and returns `error.TestUnexpectedError`. Callers guarantee
  that `actual_error_union` is an error union.

## Docs

- [Zig Test](https://ziglang.org/documentation/0.17.1/#Zig-Test)
- [The Testing Namespace](https://ziglang.org/documentation/0.17.1/#The-Testing-Namespace)
- [Test Failure](https://ziglang.org/documentation/0.17.1/#Test-Failure)
- [@typeInfo](https://ziglang.org/documentation/0.17.1/#typeInfo)
- [inline switch prongs](https://ziglang.org/documentation/0.17.1/#Inline-Switch-Prongs)
- [std.testing.expectEqualDeep](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectEqualDeep)
- [std.testing.expectApproxEqAbs](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectApproxEqAbs)
- [std.testing.expectApproxEqRel](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectApproxEqRel)
- [std.testing.expectEqualSlices](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectEqualSlices)
- [std.testing.expectStringStartsWith](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectStringStartsWith)
- [std.testing.expectError](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectError)
- [std.math.approxEqAbs](https://ziglang.org/documentation/0.17.1/std/#std.math.approxEqAbs)
- [std.math.approxEqRel](https://ziglang.org/documentation/0.17.1/std/#std.math.approxEqRel)
- [std.fmt.bufPrint](https://ziglang.org/documentation/0.17.1/std/#std.fmt.bufPrint)

## Done When

- `zig build test -Dmodule=16 -Dtask=01` passes.
