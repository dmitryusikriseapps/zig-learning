# T09: Build Test Step

## Description

Set up the tests of a project in its `build.zig`: two test artifacts, a test-only module, build
options for the tests, test filters from the command line, and one `test` step that runs everything.

## Requirements

This task has no `solution.zig`. Complete `project/build.zig` below the `TODO`; the module `slug`,
the executable and the `run` step are given. Don't edit `project/src/`: the library `src/root.zig`
and the program `src/main.zig` already contain their tests, which import `fixtures` and
`test_options`.

- `-Dtest-filter=<text>` is a list option (`[]const []const u8`) that may be given several times; it
  defaults to no filters. `-Dslow-tests` is a `bool` option that defaults to `false`.
- A `std.Build.Step.Options` step has one option, `slow_tests: bool`, with the value of
  `-Dslow-tests`. Both test root modules import it as `test_options`.
- A module with the root `src/fixtures.zig` is imported as `fixtures` by both test root modules and
  by nothing else.
- The test artifact `lib` has its own root module for `src/root.zig` (not the `slug` module, which
  the executable also uses). The test artifact `exe` has a root module for `src/main.zig` that
  imports `slug`, like the executable's. Both get the filters as `.filters`.
- The step `test` runs both test artifacts.
- The task tests run `zig build` in `project/` with a fresh `--cache-dir`, so that no test run is
  cached, and check the build summary of `--summary all`:
  - `zig build test` runs `lib` with 5 passed and 1 skipped test and `exe` with 2 passed tests:
    `7/8 tests passed (1 skipped)`;
  - `zig build test -Dslow-tests` runs all 8 tests;
  - `zig build test -Dtest-filter=fixtures` runs one test of each artifact, and
    `-Dtest-filter=isSlug -Dtest-filter=joinArgs` runs 1 test of `lib` and 2 of `exe`;
  - `zig build run -- Hello, World!` still prints `hello-world`.
- Without a fresh cache, `zig build test` reports a test run as `cached` when nothing it depends on
  changed, and doesn't run the tests again.

## Docs

- [Zig Build System](https://ziglang.org/documentation/0.17.1/#Zig-Build-System)
- [Zig Test](https://ziglang.org/documentation/0.17.1/#Zig-Test)
- [Skip Tests](https://ziglang.org/documentation/0.17.1/#Skip-Tests)
- [std.Build.addTest](https://ziglang.org/documentation/0.17.1/std/#std.Build.addTest)
- [std.Build.TestOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.TestOptions)
- [std.Build.option](https://ziglang.org/documentation/0.17.1/std/#std.Build.option)
- [std.Build.addOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.addOptions)
- [std.Build.Step.Options.addOption](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.Options.addOption)
- [std.Build.Module.addOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.addOptions)
- [std.Build.Module.addImport](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.addImport)
- [std.Build.createModule](https://ziglang.org/documentation/0.17.1/std/#std.Build.createModule)
- [std.Build.addRunArtifact](https://ziglang.org/documentation/0.17.1/std/#std.Build.addRunArtifact)
- [std.Build.Step.dependOn](https://ziglang.org/documentation/0.17.1/std/#std.Build.Step.dependOn)

## Done When

- `zig build test -Dmodule=16 -Dtask=09` passes.
