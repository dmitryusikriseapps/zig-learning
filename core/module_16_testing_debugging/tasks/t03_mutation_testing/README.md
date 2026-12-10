# T03: Mutation Testing

## Description

Write a test suite for a date library that passes on the correct implementation and fails on each of
ten deliberately buggy copies of it.

## Requirements

This task has no `solution.zig`. Write `project/tests.zig`; don't edit the other files of
`project/`.

- `project/src/date.zig` is a correct date library. Each file in `project/mutants/` is a copy of it
  with one bug, a _mutant_, described in its first line. Read the library first and write tests for
  its documented behavior and edge cases, then look at the mutants that survive.
- `tests.zig` reaches the library only through `@import("date")`; the task tests decide which file
  that module is.
- With `@import("date")` resolved to `src/date.zig`, every test passes and none is skipped.
- With `@import("date")` resolved to any file in `mutants/`, at least one test fails (or the test
  binary crashes or hangs). A mutant for which every test passes _survives_, and the task tests
  print its name and description.
- Run the tests from `project/` with `zig build test`, or against a mutant with
  `zig build test -Dmutant=m03_april_31`. The task tests run the equivalent of
  `zig test --dep date -Mroot=tests.zig -Mdate=<file>` for the library and for every mutant.

## Docs

- [Zig Test](https://ziglang.org/documentation/0.17.1/#Zig-Test)
- [Test Failure](https://ziglang.org/documentation/0.17.1/#Test-Failure)
- [The Testing Namespace](https://ziglang.org/documentation/0.17.1/#The-Testing-Namespace)
- [Test Tool Documentation](https://ziglang.org/documentation/0.17.1/#Test-Tool-Documentation)
- [std.testing.expectEqual](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectEqual)
- [std.testing.expectError](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectError)
- [std.testing.expectEqualStrings](https://ziglang.org/documentation/0.17.1/std/#std.testing.expectEqualStrings)
- [std.Io.Writer.fixed](https://ziglang.org/documentation/0.17.1/std/#std.Io.Writer.fixed)
- [std.math.Order](https://ziglang.org/documentation/0.17.1/std/#std.math.Order)

## Done When

- `zig build test -Dmodule=16 -Dtask=03` passes.
