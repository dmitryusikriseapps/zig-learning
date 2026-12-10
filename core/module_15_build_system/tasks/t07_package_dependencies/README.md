# T07: Package Dependencies

## Description

Turn a library into a package with its own `build.zig`, declare it as a dependency in
`build.zig.zon`, and pass build options from the depending package to it.

## Requirements

- Complete three files: `project/deps/mathlib/build.zig` (the package), the `.dependencies` of
  `project/build.zig.zon`, and `project/build.zig` (the program that uses it). The sources and
  `project/deps/mathlib/build.zig.zon` are finished.
- `project/deps/mathlib/src/mathlib.zig` imports a module named `mathlib_options` that declares
  `overflow`, an enum with the tags `wrap` and `saturate`. Its `add` and `mul` wrap or saturate on
  `i32` overflow accordingly.
- `deps/mathlib/build.zig`:
  - declares the standard `-Dtarget` and `-Doptimize` options and `-Doverflow=[enum]`, described as
    `Overflow policy of add and mul`, with the values `wrap` and `saturate`, default `wrap`;
  - exposes a public module named `mathlib` (root source file `src/mathlib.zig`, built for that
    target and optimize mode) that imports the options as `mathlib_options`;
  - has a `test` step, described as `Run mathlib tests`, that runs the tests of the `mathlib`
    module, so `zig build test` works inside `deps/mathlib` on its own.
- `project/build.zig.zon` declares the dependency `mathlib` with `.path = "deps/mathlib"`. A package
  from the network would instead have `.url` and `.hash`, which `zig fetch --save <url>` adds; this
  task stays offline.
- `project/build.zig`:
  - declares the standard `-Dtarget` and `-Doptimize` options and `-Doverflow=[enum]`, described as
    `Overflow policy passed to mathlib`, with the values `wrap` and `saturate` and no default of its
    own;
  - gets the package with `b.dependency("mathlib", ...)`, passing the target, the optimize mode and
    the `-Doverflow` value when one was given, so that without `-Doverflow` the default of `mathlib`
    applies;
  - builds the executable `calc` from `src/main.zig`, importing the package's `mathlib` module under
    the name `mathlib`, installs it, and has a `run` step, described as `Run calc`, that passes the
    arguments after `--`.
- `zig build run -- 2147483647 2` prints `2147483647 + 2 = -2147483647 (wrap)` and
  `2147483647 * 2 = -2 (wrap)`; with `-Doverflow=saturate` both results are `2147483647`.

## Docs

- [Zig Build System](https://ziglang.org/documentation/0.17.1/#Zig-Build-System)
- [std.Build.dependency](https://ziglang.org/documentation/0.17.1/std/#std.Build.dependency)
- [std.Build.Dependency.module](https://ziglang.org/documentation/0.17.1/std/#std.Build.Dependency.module)
- [std.Build.addModule](https://ziglang.org/documentation/0.17.1/std/#std.Build.addModule)
- [std.Build.option](https://ziglang.org/documentation/0.17.1/std/#std.Build.option)
- [std.Build.addOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.addOptions)
- [std.Build.Module.addOptions](https://ziglang.org/documentation/0.17.1/std/#std.Build.Module.addOptions)
- [std.Build.addTest](https://ziglang.org/documentation/0.17.1/std/#std.Build.addTest)

## Done When

- `zig build test -Dmodule=15 -Dtask=07` passes.
