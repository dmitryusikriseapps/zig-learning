# T02: Test Declarations

## Description

Write the tests of a small duration library yourself: named tests, doctests, tests inside a nested
struct, a test-only helper namespace and a test that skips itself, then run them with `zig test` and
test filters.

## Requirements

This task has no `solution.zig`. Complete `project/src/duration.zig`: keep the library code above
the `TODO` comments as it is (the tests change a line of it, see below) and replace the `TODO`
parts. Don't edit `project/checks/`. Run the tests from `project/` with `zig test src/duration.zig`,
add `--test-filter <text>` to run only matching tests, and set `SLOW_TESTS=1` in the environment to
run the slow one.

- `test_support` is a public namespace that has no declarations in non-test builds
  (`@import("builtin").is_test`). In test builds it has `expectRoundTrip(seconds: u64) !void`, which
  fails with a test error unless `parse(try format(seconds, &buffer))` returns `seconds`.
- The file has exactly these tests, all of which pass:
  - one unnamed top-level test that calls `std.testing.refAllDecls(@This())`, so that the tests
    inside `Tokenizer` run even when a filter skips every test that uses it;
  - the doctests `test parse` and `test format`, which check typical results of each function
    (including `0s` and a duration with every unit) and `error.NoSpaceLeft` for a short buffer;
  - `test "parse rejects malformed input"`, which checks every error of `ParseError` with
    `std.testing.expectError`;
  - `test "round trip"`, which uses `test_support.expectRoundTrip` for `1`, `3661` and
    `std.math.maxInt(u64)`;
  - `test "round trip of every minute in a week"`, which calls `expectRoundTrip` for every multiple
    of 60 from `0` to `7 * 24 * 3600` and returns `error.SkipZigTest` unless the environment
    variable `SLOW_TESTS` is set and not empty (`std.testing.environ`);
  - inside `Tokenizer`: the doctest `test next` and `test "splits amounts and units"`, which checks
    leading zeros in amounts and `error.UnknownUnit` after a valid pair.
- The task tests run `zig test` on the file and check the reported test names, for example
  `duration.decltest.parse`, `duration.test.round trip` and
  `duration.Tokenizer.test.splits amounts and units`:
  - without `SLOW_TESTS` the summary is `7 passed; 1 skipped; 0 failed.`, with it
    `All 8 tests passed.`;
  - with `--test-filter Tokenizer` exactly 3 tests run: the unnamed test and the two `Tokenizer`
    tests;
  - `project/checks/support_check.zig` calls `test_support.expectRoundTrip` from another module in a
    test build, and `project/checks/release_check.zig` fails to compile when `test_support` has
    declarations in a non-test build;
  - a copy of the file where `const seconds_per_minute = 60;` reads `61` must fail its tests.

## Docs

- [Zig Test](https://ziglang.org/documentation/0.17.1/#Zig-Test)
- [Test Declarations](https://ziglang.org/documentation/0.17.1/#Test-Declarations)
- [Doctests](https://ziglang.org/documentation/0.17.1/#Doctests)
- [Skip Tests](https://ziglang.org/documentation/0.17.1/#Skip-Tests)
- [Detecting Test Build](https://ziglang.org/documentation/0.17.1/#Detecting-Test-Build)
- [Test Tool Documentation](https://ziglang.org/documentation/0.17.1/#Test-Tool-Documentation)
- [File and Declaration Discovery](https://ziglang.org/documentation/0.17.1/#File-and-Declaration-Discovery)
- [std.testing.refAllDecls](https://ziglang.org/documentation/0.17.1/std/#std.testing.refAllDecls)
- [std.testing.environ](https://ziglang.org/documentation/0.17.1/std/#std.testing.environ)
- [std.process.Environ.containsUnempty](https://ziglang.org/documentation/0.17.1/std/#std.process.Environ.containsUnempty)
- [std.testing.expectError](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectError)

## Done When

- `zig build test -Dmodule=16 -Dtask=02` passes.
